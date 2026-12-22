---
title: "数据结构 22 · 综合项目：LRU 缓存"
date: 2026-12-22 11:00:00
categories: [编程, 数据结构]
tags: [数据结构, C++, 综合实践]
---

给缓存设置容量上限。读取或写入后把该项标记为最近使用，装满后淘汰最久没有访问的记录。希望查找和调整顺序平均只花常数时间。

<!-- more -->

## 设计思路

单独使用链表时需要线性定位，单独使用哈希表时缺少使用顺序。组合两者，链表头放最新记录，尾部放待淘汰记录，哈希表将键映射到链表节点。约定每个键只出现一次，两个容器大小始终相等。下面禁止复制，防止复制后迭代器仍指向旧链表。

## 完整示例

```cpp
#include <iostream>
#include <list>
#include <unordered_map>
#include <utility>
#include <optional>
#include <cstddef>

class Cache {
    using Items = std::list<std::pair<int, int>>;
    Items items;
    std::unordered_map<int, Items::iterator> index;
    std::size_t capacity;
public:
    explicit Cache(std::size_t n) : capacity(n) {}
    Cache(const Cache&) = delete;
    Cache& operator=(const Cache&) = delete;
    std::optional<int> get(int key) {
        auto it = index.find(key);
        if (it == index.end()) return std::nullopt;
        items.splice(items.begin(), items, it->second);
        return it->second->second;
    }
    void put(int key, int value) {
        if (!capacity) return;
        if (auto it = index.find(key); it != index.end()) {
            it->second->second = value;
            items.splice(items.begin(), items, it->second);
            return;
        }
        items.emplace_front(key, value);
        try {
            index.emplace(key, items.begin());
        } catch (...) {
            items.pop_front();
            throw;
        }
        if (items.size() > capacity) {
            index.erase(items.back().first);
            items.pop_back();
        }
    }
};

int main() {
    Cache cache(2);
    cache.put(1, 10);
    cache.put(2, 20);
    std::cout << cache.get(1).value() << ' ';
    cache.put(3, 30);
    std::cout << cache.get(2).has_value() << ' ';
    cache.put(1, 11);
    std::cout << cache.get(1).value();
}
```

预期输出

```text
10 0 11
```

## 跟踪执行过程

写入 1、2 后顺序是 [2,1]。读取 1 后变成 [1,2]。插入 3 时临时得到 [3,1,2]，从哈希表和链表同时移除 2。更新 1 不会增加长度。get 缺失时返回空 optional，所以即使值为零也能分辨是否命中。若分配哈希节点时抛异常，catch 会撤回刚刚插入的链表节点。

## 复杂度与使用边界

查找、更新、淘汰平均 O(1)，哈希退化或重新分配时单次操作可能 O(n)，存储 O(容量)。哈希表扩容会使它自己的迭代器失效，但它存放的链表迭代器仍指向原节点。get 也会改链，不能当作并发只读操作。若需线程安全，应在一次完整操作期间保护两个容器。

## 动手练习

增加容量为零、容量为一、重复更新和缓存值为零四组测试。再实现一个不改变访问顺序的 peek。

<details>
<summary>查看参考思路</summary>

容量为零时始终未命中；容量为一时新键淘汰旧键；重复更新只替换值；零值要用 has_value 检查。peek 可声明为 const，只调用 find 并返回值副本，不调用 splice。用容量 2 依次写 1、2，peek(1) 后写 3，验证淘汰的是 1。

</details>

---

- {% post_link 编程/数据结构/00-学习路线与选型指南 "00 学习路线与选型指南" %}
- {% post_link 编程/数据结构/21-线段树与区间最大值 "21 线段树与区间最大值" %}
- {% post_link 编程/数据结构/23-懒标记线段树与仿射变换 "进阶篇 23 懒标记线段树与仿射变换" %}
