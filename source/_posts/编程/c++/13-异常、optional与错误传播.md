---
title: "C++ 13 · 异常、optional 与错误传播"
date: 2026-12-22 10:00:18
categories: [编程, C++]
tags: [C++, 错误处理]
---

设备可能尚未上报温度，也可能上报了超出物理范围的值。接口怎样表达两种不同情况？

<!-- more -->

## 选一种能指导调用者的返回方式

`optional<T>` 表示可能没有 T，适合查询无结果的场景。异常适合操作不能完成且需跨层传播的失败。需要同时传递结构化错误时可用自定义结果类型，C++23 还提供 std::expected。本课使用 C++20。

抛出异常后，控制流寻找匹配的 catch。栈展开会析构沿途已完成构造的自动对象。通常按值抛出，按 const 引用捕获，具体类型的捕获放在基类之前。

## 可运行示例

```cpp
#include <iostream>
#include <optional>
#include <stdexcept>

std::optional<int> read(int raw) {
    if (raw == -999) return std::nullopt;
    if (raw < -50 || raw > 120)
        throw std::out_of_range("range");
    return raw;
}

int main() {
    for (int raw : {0, -999, 150}) {
        try {
            auto t = read(raw);
            if (t) std::cout << *t << ' ';
            else std::cout << "missing ";
        } catch (const std::out_of_range& e) {
            std::cout << e.what() << ' ';
        }
    }
    std::cout << '\n';
}
```

预期输出

```text
0 missing range
```

## 零值也能存在

if (t) 检查有无值，所以合法的零仍会打印。对空 optional 使用星号解引用违反前置条件。value() 会在空时抛出 bad_optional_access，value_or 则提供后备值。把缺失值替换为零可能改变平均数，应明确业务语义。

基本异常保证要求失败后对象仍有效且不泄漏。强保证要求失败后原状态不变，可以先在临时对象上完成工作，成功后再交换。异常逃出 noexcept 函数会导致程序终止。

## 动手练习

将 try 移到循环外，再把 150 放在首位，会处理后面的数据吗？

<details>
<summary>查看参考思路</summary>

不会。异常会直接转移到循环外的处理器。批处理允许逐条失败时，应把捕获放到单条记录的处理边界，记录行号并明确是否继续。

</details>

---

- {% post_link 编程/c++/00-学习路线与实验环境 "返回 00 学习路线与实验环境" %}
- {% post_link 编程/c++/12-继承、虚函数与组合 "上一篇 12 继承、虚函数与组合" %}
- {% post_link 编程/c++/14-顺序容器与迭代器失效 "下一篇 14 顺序容器与迭代器失效" %}
