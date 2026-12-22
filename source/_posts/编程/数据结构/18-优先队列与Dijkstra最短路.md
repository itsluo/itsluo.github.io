---
title: "数据结构 18 · 优先队列与 Dijkstra 最短路"
date: 2026-12-22 11:00:04
categories: [编程, 数据结构]
tags: [数据结构, C++, 图论]
---

直达路线费用为 7，中转两段只要 2 和 1。怎样找到加权图中总费用最小的路径？

<!-- more -->

## 设计思路

所有边权必须非负。dist 保存目前找到的最短候选距离。若走到 u 再沿边到 v 更便宜，就降低 dist[v]，这一步称为松弛。小顶堆负责取出距离最小的候选。示例约定权重和路径总和足够小，不会使 long long 溢出。

## 完整示例

```cpp
#include <iostream>
#include <vector>
#include <queue>
#include <functional>
#include <utility>
#include <limits>

int main() {
    using Edge = std::pair<int, int>;
    using State = std::pair<long long, int>;
    std::vector<std::vector<Edge>> g(4);
    g[0] = { {1, 7}, {2, 2} };
    g[2] = { {1, 1}, {3, 8} };
    g[1] = { {3, 3} };
    std::vector<long long> dist(4, std::numeric_limits<long long>::max());
    std::priority_queue<State, std::vector<State>, std::greater<State>> q;
    dist[0] = 0;
    q.emplace(0, 0);
    while (!q.empty()) {
        auto [d, u] = q.top();
        q.pop();
        if (d != dist[u]) continue;
        for (auto [v, w] : g[u]) {
            if (d + w >= dist[v]) continue;
            dist[v] = d + w;
            q.emplace(dist[v], v);
        }
    }
    for (auto d : dist) std::cout << d << ' ';
}
```

预期输出

```text
0 3 2 6
```

## 跟踪执行过程

第一次访问 0 时，1 的距离暂为 7。弹出 2 后发现经 2 到 1 只要 3。新记录直接入堆，旧的 7 仍在堆中，随后由距离检查丢弃。再经过 1 到 3，费用由 10 降为 6。

## 复杂度与使用边界

为什么最小有效候选可以确定？若还有更短路线，看这条路上第一个未确定的点。它已经从前驱得到候选，后续边又不能降低费用，所以该候选本应更早被取出。允许重复入堆时，时间 O(V+E log(E+1))，额外空间 O(V+E)。

## 动手练习

如果只关心节点 1，发现距离 7 时能立即返回吗？

<details>
<summary>查看参考思路</summary>

不能。要在弹出节点 1 且排除过期记录后返回。若图含负权边，这个提前返回的正确性依据就不成立，应选择适用于负权的算法。

</details>

---

- {% post_link 编程/数据结构/00-学习路线与选型指南 "00 学习路线与选型指南" %}
- {% post_link 编程/数据结构/17-拓扑排序与依赖检测 "17 拓扑排序与依赖检测" %}
- {% post_link 编程/数据结构/19-并查集与动态连通性 "19 并查集与动态连通性" %}
