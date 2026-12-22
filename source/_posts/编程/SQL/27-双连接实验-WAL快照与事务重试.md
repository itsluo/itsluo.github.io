---
title: "SQL 27 · 双连接实验：WAL 快照与事务重试"
date: 2026-12-22 15:00:48
categories: [编程, SQL]
tags: [SQL, 进阶专题, SQLite]
---

读取库存后另一个连接完成扣减。原连接继续更新，为什么即使没有正在写入的事务也可能收到数据库繁忙错误？

<!-- more -->

## 让冲突按确定顺序发生

使用临时文件数据库并开启 WAL。两个普通内存连接各有自己的数据库，无法模拟同一个文件上的冲突。设置 isolation_level=None 由示例显式控制事务，timeout=0 让锁冲突立即报告。无需线程，顺序交错两条连接就能复现问题。

连接 A 建立读快照后，B 以自动提交方式把库存从 1 改为 0。A 在同一个事务中仍然读到旧值。此时尝试把旧快照升级为写事务，SQLite 会拒绝从过时状态继续写入。

## 可复现实验

将代码保存为 demo.py，执行 `python3 demo.py`。仅使用标准库，实测 SQLite 3.37.2。

```python
import sqlite3
from tempfile import TemporaryDirectory
from pathlib import Path

with TemporaryDirectory() as folder:
    path = Path(folder) / "shop.db"
    a = sqlite3.connect(path, isolation_level=None, timeout=0)
    b = sqlite3.connect(path, isolation_level=None, timeout=0)
    try:
        mode = a.execute("PRAGMA journal_mode=WAL").fetchone()[0]
        assert mode == "wal"
        a.execute("CREATE TABLE stock(id INTEGER PRIMARY KEY, qty INT CHECK(qty>=0))")
        a.execute("INSERT INTO stock VALUES(1,1)")
        read = "SELECT qty FROM stock WHERE id=1"
        take = "UPDATE stock SET qty=qty-1 WHERE id=1 AND qty>0"
        a.execute("BEGIN")
        print("first", a.execute(read).fetchone()[0])
        changed = b.execute(take).rowcount
        assert changed == 1
        print("snapshot", a.execute(read).fetchone()[0])
        try:
            a.execute(take)
        except sqlite3.OperationalError as error:
            code = getattr(error, "sqlite_errorcode", None)
            if code != 517 and not (code is None and "locked" in str(error)):
                raise
            print("conflict")
            a.rollback()
        else:
            raise AssertionError("expected stale snapshot")
        a.execute("BEGIN IMMEDIATE")
        changed = a.execute(take).rowcount
        a.commit()
        print("updated", changed, "remaining", b.execute(read).fetchone()[0])
    finally:
        a.close()
        b.close()
```

本机输出

```text
first 1
snapshot 1
conflict
updated 0 remaining 0
```

## 为什么延长等待时间没有用

A 的两次 SELECT 都读到 1，是因为两次读取基于同一快照。B 已经提交，旧快照不会随着等待升级为新快照。需要回滚，然后从事务起点重新读数据、重新验证条件。新的事务发现库存为零，条件更新影响零行，应用应报告无库存。

SQLite 扩展错误码 SQLITE_BUSY_SNAPSHOT 为 517。旧版 Python 的异常可能没有 sqlite_errorcode 属性，此时应同时检查异常文本，不能在生产代码中无条件吞掉所有 OperationalError。普通写锁争用与过期快照的恢复路径不同。

## 从实验到业务协议

只有一步扣减时，直接执行带条件的 UPDATE 并检查影响行数即可。多步读改写可考虑 BEGIN IMMEDIATE 提前竞争写入资格，但会延长对其他写入者的阻塞。把文件操作、网络调用放在写事务之外，缩短持锁时间。

若事务涉及订单、扣库存和异步通知，可在同一事务中保存订单、库存变更与待发送事件。消费者按唯一业务编号去重。重试数据库事务时不能把已发送的外部通知盲目再发一次。

## 变式练习

若把 A 最初的 BEGIN 改成 BEGIN IMMEDIATE，冲突会移动到哪一步？

<details>
<summary>展开推导与参考答案</summary>

A 会首先取得写入资格，B 的 UPDATE 在 timeout=0 下通常立即遇到写锁冲突。原示例需要改为捕获 B 的异常，再让 A 完成或回滚。读写可以并存不代表两个连接能同时写入。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "目录 00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/26-索引实验-从逐行过滤到覆盖扫描 "上一篇 26 索引实验：从逐行过滤到覆盖扫描" %}
