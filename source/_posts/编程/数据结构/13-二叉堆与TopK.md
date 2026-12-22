---
title: "数据结构 13 · 二叉堆与 Top K"
date: 2026-12-22 11:00:09
categories: [编程, 数据结构]
tags: [数据结构, C++, 查找与树]
---

数据源不断产生延迟值，如何只保留最大的三个，而不用存储全部读数？

<!-- more -->

## 设计思路

二叉堆是满足父子优先级约束的完全二叉树。按层紧凑存储时，从 0 开始编号，左右孩子在 2i+1 与 2i+2，非根节点的父亲在 (i−1)/2。插入在尾部上浮，删除根时用最后一个元素补位并下沉。堆只保证根最优，兄弟间不一定有序。

## 完整示例

```cpp
#include <iostream>
#include <queue>
#include <vector>
#include <functional>

int main() {
    constexpr std::size_t k = 3;
    std::priority_queue<int, std::vector<int>, std::greater<int>> best;
    for (int x : {4, 9, 1, 8, 3, 10}) {
        best.push(x);
        if (best.size() > k) best.pop();
    }
    while (!best.empty()) {
        std::cout << best.top() << ' ';
        best.pop();
    }
}
```

预期输出

```text
8 9 10
```

## 跟踪执行过程

目标是最大三个，但需要淘汰的是候选里最小的，所以使用小顶堆。处理前三项后保留 1、4、9；加入 8 淘汰 1；加入 3 又淘汰 3；加入 10 淘汰 4。弹出时按升序排列，若要降序展示还需反转结果。

## 复杂度与使用边界

查看堆顶 O(1)，插入或弹出 O(log n)。本题输入 n 项，维护时间 O(n log(k+1))，额外空间 O(k+1)。批量建立全量堆可从最后一个非叶节点向上逐个下沉，许多节点接近叶子，总建堆成本 O(n)。

## 动手练习

若 k 为零或存在重复值，示例语义如何？

<details>
<summary>查看参考思路</summary>

k 为零时每次立即弹出，最终结果为空。重复值按出现次数保留。若需要不同的前三名，可同时维护候选集合，在淘汰时同步删除集合中的键。

</details>

---

- {% post_link 编程/数据结构/00-学习路线与选型指南 "00 学习路线与选型指南" %}
- {% post_link 编程/数据结构/12-平衡树与AVL旋转 "12 平衡树与 AVL 旋转" %}
- {% post_link 编程/数据结构/14-字典树与前缀检索 "14 字典树与前缀检索" %}
