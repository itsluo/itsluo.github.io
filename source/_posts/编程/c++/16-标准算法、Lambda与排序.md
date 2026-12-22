---
title: "C++ 16 · 标准算法、Lambda 与排序"
date: 2026-12-22 10:00:15
categories: [编程, C++]
tags: [C++, STL]
---

给设备记录按分数降序排序，同分时按名字升序。只保留达到阈值的记录。

<!-- more -->

## 把策略作为参数

标准算法通常处理半开迭代器区间。Lambda 由捕获列表、参数列表和函数体组成。按值捕获保存创建时的副本，按引用捕获访问外部对象。若回调会延迟执行，引用目标必须活得足够久。

排序比较器的含义是左对象是否应排在右对象前。它必须满足严格弱序，尤其 comp(x,x) 必须为假。把大于写成大于等于会违反前置条件。

## 可运行示例

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <string>

struct Entry { std::string name; int score; };

int main() {
    std::vector<Entry> v{{"B", 8}, {"C", 4}, {"A", 8}};
    int pass = 6;
    std::erase_if(v, [pass](const Entry& e) { return e.score < pass; });
    std::sort(v.begin(), v.end(), [](const Entry& a, const Entry& b) {
        if (a.score != b.score) return a.score > b.score;
        return a.name < b.name;
    });
    for (const auto& e : v) std::cout << e.name << e.score << ' ';
    std::cout << '\n';
}
```

预期输出

```text
A8 B8
```

## 稳定性与成本

过滤线性扫描，排序需要 O(n log n) 次比较。先过滤能减少参与排序的对象。若需求改为同分保持输入顺序，应去掉名字比较并使用 stable_sort。若只想找到最大值，可用 max_element 线性扫描。

常用算法还有 find_if、count_if 和 accumulate。累加初值决定累加器类型，求浮点数总和用 0.0，使用整数初值 0 会在中间步骤损失小数。

## 动手练习

将 pass 改为 8，创建一个捕获 pass 的判断函数后再把外部 pass 改为 9。分别预测两种捕获方式的结果。

<details>
<summary>查看参考思路</summary>

按值捕获仍按 8 判断，A 和 B 留下。按引用捕获会看到 9，两项都被移除。若返回判断函数供外部长期调用，优先按值捕获。

</details>

---

- {% post_link 编程/c++/00-学习路线与实验环境 "返回 00 学习路线与实验环境" %}
- {% post_link 编程/c++/15-关联容器与词频统计 "上一篇 15 关联容器与词频统计" %}
- {% post_link 编程/c++/17-二分查找与复杂度分析 "下一篇 17 二分查找与复杂度分析" %}
