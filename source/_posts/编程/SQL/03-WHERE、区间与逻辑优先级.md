---
title: "SQL 03 · WHERE、区间与逻辑优先级"
date: 2026-12-22 12:00:20
categories: [编程, SQL]
tags: [SQL, SQLite, 建模与基础查询]
---

如何选出两位指定会员中金额达到十元的已支付订单？

<!-- more -->

## 设计思路

WHERE 在结果保留条件为真的行。等号用于相等判断，<> 表示不相等。IN 表达多个候选，BETWEEN 包含两端。AND 优先于 OR，混合条件建议用括号明确业务范围。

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
SELECT id, member_id, cents
FROM orders
WHERE member_id IN (1, 2)
  AND status = 'paid'
  AND cents BETWEEN 1000 AND 2500
ORDER BY id;
```

## 运行结果

```text
id | member_id | cents
101 | 1 | 1200
102 | 2 | 2500
104 | 1 | 1200
```

订单 102 正好位于上界，因此被保留。103 的会员匹配，但未付款且金额不足。若写成 member_id = 1 OR member_id = 2 AND status = 'paid'，会员 1 的未付款订单也会漏进来。

## 使用边界

筛选条件的书写顺序不能当作程序里的执行顺序。数据库可以改写条件。遇到除零风险时可用 NULLIF 显式定义零分母行为。连续的时间区间最好使用左闭右开，避免相邻月份把边界记录统计两次。

## 动手练习

把最高金额限制改成严格小于 2500，保留下来的订单有哪些？

<details>
<summary>查看参考思路</summary>

用 cents >= 1000 AND cents < 2500 替换 BETWEEN，结果只有 101、104。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/02-SELECT、别名与表达式 "02 SELECT、别名与表达式" %}
- {% post_link 编程/SQL/04-NULL与三值逻辑 "04 NULL 与三值逻辑" %}
