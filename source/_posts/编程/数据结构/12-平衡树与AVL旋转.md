---
title: "数据结构 12 · 平衡树与 AVL 旋转"
date: 2026-12-22 11:00:10
categories: [编程, 数据结构]
tags: [数据结构, C++, 查找与树]
---

插入 30、20、10 后搜索树变成左链。如何在不打乱有序关系的情况下把 20 提升为根？

<!-- more -->

## 设计思路

AVL 约定每个节点的左右子树高度差绝对值不超过 1。令平衡因子为左高减右高。插入后沿路径向上更新高度，发现 +2 时检查左孩子。若左孩子左侧更高，做一次右旋。下面先实现这一项局部操作，节点由 main 持有。

## 完整示例

```cpp
#include <iostream>
#include <algorithm>

struct Node {
    int key;
    Node *left = nullptr, *right = nullptr;
    int height = 1;
};
int height(Node* x) { return x ? x->height : 0; }
void update(Node* x) {
    x->height = 1 + std::max(height(x->left), height(x->right));
}
Node* rotateRight(Node* y) {
    Node* x = y->left;
    y->left = x->right;
    x->right = y;
    update(y);
    update(x);
    return x;
}

int main() {
    Node a{10}, b{20}, c{30};
    b.left = &a;
    c.left = &b;
    update(&b);
    update(&c);
    Node* root = rotateRight(&c);
    std::cout << root->key << ' ' << root->height << ' '
              << root->right->key;
}
```

预期输出

```text
20 2 30
```

## 跟踪执行过程

设 x 是 y 的左孩子。x 原来的右子树所有键都在 x 与 y 之间，恰好可以成为 y 的左子树。先保存这条连接再改变父子关系。旧根 y 变成新根 x 的孩子，必须先更新 y 的高度。调用前保证 y 及其左孩子非空。

## 复杂度与使用边界

LL 型右旋，RR 型左旋。LR 型先左旋左孩子再右旋根，RL 型相反。一次旋转 O(1)。高度为 h 的最少节点数满足 N(h)=1+N(h−1)+N(h−2)，增长至少呈指数级，因此 AVL 的高度为 O(log n)。完整删除还需继续向祖先检查。

## 动手练习

插入 30、10、20 属于哪种情况？直接右旋是否足够？

<details>
<summary>查看参考思路</summary>

属于 LR。直接右旋会让 10 成为根，仍然失衡。先把 10 和 20 左旋，再对 30 右旋，最终 20 为根。

</details>

---

- {% post_link 编程/数据结构/00-学习路线与选型指南 "00 学习路线与选型指南" %}
- {% post_link 编程/数据结构/11-二叉搜索树与删除策略 "11 二叉搜索树与删除策略" %}
- {% post_link 编程/数据结构/13-二叉堆与TopK "13 二叉堆与 Top K" %}
