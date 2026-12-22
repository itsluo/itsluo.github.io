---
title: "C++ 07 · 数组、指针与 span"
date: 2026-12-22 10:00:24
categories: [编程, C++]
tags: [C++, 内存]
---

同一个求和函数如何同时接受固定数组和动态数组，还能知道元素个数？

<!-- more -->

## 从地址到范围

对象占有存储空间。对对象取地址得到指针，解引用一个指向有效对象的指针可访问该对象。空指针 nullptr 可以表示缺席，不能解引用。数组在许多表达式中转换成首元素指针，长度信息随之丢失。函数参数中的 int a[] 实际会调整成 int*。

std::array 的长度是类型的一部分。C++20 的 span 把连续内存视为一段带长度的范围，不复制元素。下面使用只读视图，调用方仍负责存储。

## 可运行示例

```cpp
#include <iostream>
#include <array>
#include <span>
#include <vector>

int sum(std::span<const int> xs) {
    int result{};
    for (int x : xs) result += x;
    return result;
}

int main() {
    std::array<int, 3> a{2, 4, 6};
    int* p = a.data();
    *(p + 1) = 5;
    std::vector<int> b{10, 20};
    std::cout << sum(a) << ' ' << sum(b) << '\n';
}
```

预期输出

```text
13 30
```

## 指针算术的边界

p+1 前进一个 int 元素，等价访问 a[1]。只在同一数组内及其尾后位置进行这种运算，尾后位置可以作哨兵，不能读取。C++20 的 span 下标运算不保证检查越界。

一旦 vector 扩容并搬迁元素，旧指针和视图就会失效。把 span 保存到长期存活的对象前，要确认提供存储的对象也能活那么久。局部计算中临时构造视图更容易推理。

## 动手练习

对 a 创建 span，只传入最后两个元素，再尝试空视图。

<details>
<summary>查看参考思路</summary>

用 std::span<const int>(a).subspan(1) 得到 5、6，和为 11。默认构造的 std::span<const int>{} 长度为零，范围循环一次也不执行。

</details>

---

- {% post_link 编程/c++/00-学习路线与实验环境 "返回 00 学习路线与实验环境" %}
- {% post_link 编程/c++/06-字符串与严格输入解析 "上一篇 06 字符串与严格输入解析" %}
- {% post_link 编程/c++/08-对象生命周期、栈与动态存储 "下一篇 08 对象生命周期、栈与动态存储" %}
