---
title: "SQL 22 · 参数绑定与 Python 数据访问"
date: 2026-12-22 12:00:01
categories: [编程, SQL]
tags: [SQL, SQLite, 数据库工程]
---

应用根据会员编号和订单状态取数据。如何让输入作为值传给数据库，同时复用固定的查询结构？

<!-- more -->

## 设计思路

SQLite 的问号占位符表示运行时参数。SQL 编辑器中可以用参数 CTE 模拟一次输入，实际 Python 应用直接使用 execute 的第二个参数。两种写法都把条件与业务数据的来源分开，下面先演示查询逻辑。

## 查询实验

使用{% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}中的内存库，或在全新的 SQLite 连接中先执行下方初始化脚本。

<details>
<summary>展开本章建表与样例数据</summary>

```sql
PRAGMA foreign_keys = ON;
CREATE TABLE members (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT
);
CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES members(id),
    cents INTEGER NOT NULL CHECK (cents >= 0),
    status TEXT NOT NULL CHECK (status IN ('paid','pending','refunded')),
    created_at TEXT NOT NULL
);
INSERT INTO members VALUES
    (1,'小林','重庆'), (2,'阿青','成都'),
    (3,'小雨',NULL), (4,'小周','重庆');
INSERT INTO orders VALUES
    (101,1,1200,'paid','2026-11-28T09:00:00'),
    (102,2,2500,'paid','2026-11-30T10:00:00'),
    (103,1,550,'pending','2026-12-01T08:00:00'),
    (104,1,1200,'paid','2026-12-02T10:00:00'),
    (105,3,800,'paid','2026-12-02T10:00:00'),
    (106,2,900,'refunded','2026-12-03T12:00:00'),
    (107,3,125,'paid','2026-12-04T18:00:00');
```

</details>

```sql
WITH params(member_id, status) AS (VALUES (1, 'paid'))
SELECT o.id, o.cents
FROM orders AS o JOIN params AS p
  ON o.member_id = p.member_id AND o.status = p.status
ORDER BY o.id;
```

## 运行结果

```text
id | cents
101 | 1200
104 | 1200
```

小林三笔中只有 101 和 104 满足条件。在导读提供的 Python 脚本里，初始化连接后可以直接运行下面的调用。问号外不需要再加引号，单个参数的元组末尾要加逗号。

将下面代码放在 run.py 的 db.executescript 调用之后、关闭连接之前。

```python
sql = "SELECT id, cents FROM orders WHERE member_id = ? AND status = ? ORDER BY id"
for order_id, cents in db.execute(sql, (1, "paid")):
    print(order_id, cents)
```

## 使用边界

参数用于值，无法将表名或 ASC、DESC 当作值绑定。若允许用户选择排序方式，应把界面选项映射到预先定义的完整查询。返回大量结果时可以迭代游标，避免一次把所有行装进内存。写入操作还应定义事务范围和失败回滚策略。

## 动手练习

只按会员编号筛选时，Python 中第二个参数应该怎样传？

<details>
<summary>查看参考思路</summary>

使用 (1,) 表示只有一个元素的元组。写成 (1) 只是带括号的整数。去掉状态条件并按编号排序应得到 101、103、104。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/21-联合索引与执行计划 "21 联合索引与执行计划" %}
- {% post_link 编程/SQL/23-综合项目-会员月度经营报表 "23 综合项目：会员月度经营报表" %}
