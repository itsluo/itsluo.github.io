---
title: "SQL 02 · SELECT、别名与表达式"
date: 2026-12-22 12:00:21
categories: [编程, SQL]
tags: [SQL, SQLite, 建模与基础查询]
---

订单表按分存钱，报表却要展示元。怎样换算又不修改原始金额？

<!-- more -->

## 设计思路

SELECT 决定结果中出现的列，FROM 指定来源。表达式对每行独立计算，AS 给输出列取名。先选取足够辨认记录的主键，再加入派生列，调试时能直接对照原数据。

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
SELECT id, cents, cents / 100 AS whole,
       cents / 100.0 AS yuan
FROM orders
WHERE id IN (101, 103, 107)
ORDER BY id;
```

## 运行结果

```text
id | cents | whole | yuan
101 | 1200 | 12 | 12.0
103 | 550 | 5 | 5.5
107 | 125 | 1 | 1.25
```

在 SQLite 中，两个整数相除会截去小数部分。订单 107 的 125 分用整数除法只剩 1，使用 100.0 才能得到 1.25。给运算结果取别名只改变结果列名，原表中的 cents 没有变化。

## 使用边界

金额合计应先对整数分求和，最后换算显示。过早转成浮点数会引入近似误差。不同数据库对整数除法处理不同，迁移查询时先用 5 除以 2 做一个最小实验。正式接口尽量列出字段，避免 SELECT * 在新增列后悄悄改变结果结构。

## 动手练习

额外输出每笔订单距 2000 分还差多少，允许负差额。

<details>
<summary>查看参考思路</summary>

在选择列表加入 2000 - cents AS gap。订单 101、103、107 分别得到 800、1450、1875。把 2000 改成 500 可检验负数。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/01-关系模型、主键与外键 "01 关系模型、主键与外键" %}
- {% post_link 编程/SQL/03-WHERE、区间与逻辑优先级 "03 WHERE、区间与逻辑优先级" %}
