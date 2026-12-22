---
title: "SQL 08 · 聚合函数、分组与 HAVING"
date: 2026-12-22 12:00:15
categories: [编程, SQL]
tags: [SQL, SQLite, 聚合与多表查询]
---

找出至少有两笔已付款订单的会员，并列出总额与平均客单价。

<!-- more -->

## 设计思路

先按订单状态筛选明细，再按会员编号分组。COUNT(*) 统计行数，COUNT(列) 忽略 NULL，SUM 和 AVG 忽略缺失值。HAVING 作用于形成后的组，可以用聚合值作为过滤条件。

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
SELECT member_id, COUNT(*) AS n,
       SUM(cents) AS total, AVG(cents) AS average
FROM orders
WHERE status = 'paid'
GROUP BY member_id
HAVING COUNT(*) >= 2
ORDER BY total DESC;
```

## 运行结果

```text
member_id | n | total | average
1 | 2 | 2400 | 1200.0
3 | 2 | 925 | 462.5
```

小林有三笔订单，但 103 在分组前被排除。小雨的 800 和 125 合计 925，平均 462.5 分。阿青只有一笔已支付订单，虽然金额最大，依旧不满足笔数要求。

## 使用边界

常用逻辑顺序是 FROM、WHERE、GROUP BY、HAVING、SELECT、ORDER BY、LIMIT。它帮助解释字段的可见性，实际执行计划可以不同。不要随意选择不在分组键中的普通列，否则某些数据库拒绝查询，SQLite 也可能给出任意一行的值。

## 动手练习

需要显示每组不同金额的数量，如何避免两笔 1200 重复计数？

<details>
<summary>查看参考思路</summary>

增加 COUNT(DISTINCT cents)。小林得到 1，小雨得到 2。注意金额去重不等于订单去重。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/07-日期、时间与月度边界 "07 日期、时间与月度边界" %}
- {% post_link 编程/SQL/09-条件聚合与业务指标 "09 条件聚合与业务指标" %}
