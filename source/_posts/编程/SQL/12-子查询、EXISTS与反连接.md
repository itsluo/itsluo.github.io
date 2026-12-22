---
title: "SQL 12 · 子查询、EXISTS 与反连接"
date: 2026-12-22 12:00:11
categories: [编程, SQL]
tags: [SQL, SQLite, 聚合与多表查询]
---

运营想找从未下过单的会员。是否一定要把所有订单取出并分组？

<!-- more -->

## 设计思路

相关子查询可以引用外层当前行。EXISTS 关心是否至少存在一行，投影写 SELECT 1 就足够。NOT EXISTS 正好适合检查没有匹配记录的情况。标量子查询用于需要单个值的场景，例如与全表平均金额比较。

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
SELECT m.id, m.name
FROM members AS m
WHERE NOT EXISTS (
    SELECT 1 FROM orders AS o
    WHERE o.member_id = m.id
)
ORDER BY m.id;
```

## 运行结果

```text
id | name
4 | 小周
```

对前三位会员，都能找到至少一条匹配订单。小周没有匹配，NOT EXISTS 为真。如果想找从未付款者，可在子查询内增加支付条件。外层每名会员最多出现一次，无需 DISTINCT。

## 使用边界

NOT IN 在子查询可能返回 NULL 时容易产生未知值。例如 4 NOT IN (1, NULL) 的结果为未知。这里 orders.member_id 非空，但真实数据源未必有此保证。给关联键建立合适的索引，可以减少重复查找。

## 动手练习

筛选支付金额高于全部已支付订单平均金额的订单。

<details>
<summary>查看参考思路</summary>

外层限定 paid，并增加 cents > (SELECT AVG(cents) FROM orders WHERE status = 'paid')。平均值为 1165 分，符合条件的是 101、102、104。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/11-多表连接与重复计费 "11 多表连接与重复计费" %}
- {% post_link 编程/SQL/13-集合运算与会员对比 "13 集合运算与会员对比" %}
