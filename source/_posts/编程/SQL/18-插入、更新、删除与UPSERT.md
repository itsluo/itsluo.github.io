---
title: "SQL 18 · 插入、更新、删除与 UPSERT"
date: 2026-12-22 12:00:05
categories: [编程, SQL]
tags: [SQL, SQLite, 数据库工程]
---

收到同一位会员的重复资料时，怎样新增或更新指定字段，又不覆盖其他信息？

<!-- more -->

## 设计思路

INSERT 明确列出目标列，UPDATE 用 SET 指定新值，DELETE 删除满足条件的整行。UPSERT 利用唯一约束识别重复记录。下面只在内存练习库操作，先插入，再模拟同一编号的重复导入。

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
INSERT INTO members(id, name, city) VALUES (5, '小梅', NULL);
INSERT INTO members(id, name, city) VALUES (5, '梅子', '上海')
ON CONFLICT(id) DO UPDATE SET city = excluded.city;
UPDATE members SET city = '杭州' WHERE id = 5 AND city = '上海';
INSERT INTO members(id, name) VALUES (6, '临时');
DELETE FROM members WHERE id = 6;
SELECT id, name, city FROM members WHERE id >= 5 ORDER BY id;
```

## 运行结果

```text
id | name | city
5 | 小梅 | 杭州
```

第二次插入触发主键冲突。excluded.city 指向候选新行的上海，SET 只更新城市，因此名字保留小梅。随后 UPDATE 既检查编号也检查原城市，数据不符合预期时不会被改动。最后删除独立的临时记录。

## 使用边界

修改真实数据前应先用相同条件 SELECT 主键和数量，再用事务执行并核对影响行数。缺少 WHERE 通常会影响整张表。SQLite 的 INSERT OR REPLACE 可能先删除冲突行再插入，涉及外键和触发器时不能与 UPDATE 混为一谈。

## 动手练习

若重复导入中的城市为空，希望保留旧城市，怎样修改？

<details>
<summary>查看参考思路</summary>

把赋值改为 city = COALESCE(excluded.city, members.city)。若业务支持用户主动清空城市，需要额外区分缺少字段和明确清空。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/17-累计值、移动平均与环比 "17 累计值、移动平均与环比" %}
- {% post_link 编程/SQL/19-事务、回滚与保存点 "19 事务、回滚与保存点" %}
