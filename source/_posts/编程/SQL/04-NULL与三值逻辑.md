---
title: "SQL 04 · NULL 与三值逻辑"
date: 2026-12-22 12:00:19
categories: [编程, SQL]
tags: [SQL, SQLite, 建模与基础查询]
---

会员没有填写城市时，查询“城市不等于重庆”会包含他吗？

<!-- more -->

## 设计思路

NULL 表示未知或缺失。比较未知值通常得到 UNKNOWN。WHERE 只保留 TRUE，所以等于重庆和不等于重庆的两组结果加起来可能少于总行数。判断缺失要使用 IS NULL。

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
SELECT id, name, COALESCE(city, '未填写') AS location,
       CASE WHEN city IS NULL THEN 'unknown'
            WHEN city = '重庆' THEN 'local'
            ELSE 'other' END AS kind
FROM members
ORDER BY id;
```

## 运行结果

```text
id | name | location | kind
1 | 小林 | 重庆 | local
2 | 阿青 | 成都 | other
3 | 小雨 | 未填写 | unknown
4 | 小周 | 重庆 | local
```

COALESCE 从左到右选择首个非 NULL 表达式，适合给展示结果提供备用文本。CASE 按条件依次匹配。小雨的城市仍然未知，不应因为展示了“未填写”就把这四个字写回数据库。

## 使用边界

空字符串与 NULL 在 SQLite 中不同。要统一处理仅含普通空格的城市字段，可用 NULLIF(TRIM(city), '')。若只想选外地和未知城市，使用 city <> '重庆' OR city IS NULL。

## 动手练习

WHERE NOT (city = '重庆') 能筛出小雨吗？

<details>
<summary>查看参考思路</summary>

不能。未知取反仍然未知。包含未知项时必须明确增加 IS NULL 分支。

</details>

---

- {% post_link 编程/SQL/00-学习路线与练习数据库 "00 学习路线与练习数据库" %}
- {% post_link 编程/SQL/03-WHERE、区间与逻辑优先级 "03 WHERE、区间与逻辑优先级" %}
- {% post_link 编程/SQL/05-排序、去重与稳定分页 "05 排序、去重与稳定分页" %}
