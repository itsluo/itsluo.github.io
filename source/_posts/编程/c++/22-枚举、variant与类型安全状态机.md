---
title: "C++ 22 · 枚举、variant 与类型安全状态机"
date: 2026-12-22 10:00:09
categories: [编程, C++]
tags: [C++, 现代C++]
---

网络请求有等待、成功、失败三种状态。多个布尔变量可能同时宣称成功与失败，怎样从类型上避免矛盾？

<!-- more -->

## 让每个状态只带必要信息

若所有状态都不携带数据，可以使用 enum class。若成功需要正文、失败需要错误码，可以让每种状态拥有独立结构，再用 variant 保存其中一种。相比手动维护 union 的活动成员，variant 会管理成员生命周期。

std::visit 将当前活动值交给访问器。访问器必须能处理每一种备选类型，且返回类型和值类别符合要求。泛型 Lambda 配合 if constexpr 可以按类型编译对应分支。

## 可运行示例

```cpp
#include <iostream>
#include <variant>
#include <string>
#include <type_traits>

struct Waiting {};
struct Success { std::string body; };
struct Failure { int code; };
using Result = std::variant<Waiting, Success, Failure>;

void print(const Result& r) {
    std::visit([](const auto& value) {
        using T = std::remove_cvref_t<decltype(value)>;
        if constexpr (std::is_same_v<T, Waiting>) std::cout << "wait";
        else if constexpr (std::is_same_v<T, Success>) std::cout << value.body;
        else std::cout << value.code;
    }, r);
    std::cout << '\n';
}

int main() {
    Result r;
    print(r);
    r = Success{"ok"};
    print(r);
    r = Failure{404};
    print(r);
}
```

预期输出

```text
wait
ok
404
```

## 检查与读取

默认构造要求第一种类型可以默认构造，这里初始状态为 Waiting。如果只关心失败状态，使用 `std::get_if<Failure>`(&r)，不匹配时得到空指针。直接 get 错误类型会抛出 bad_variant_access。

variant 限制了状态表示，却没有自动限制转移顺序。若规定成功后不得再写失败，可把 r 设为私有成员，在完成请求的方法中检查当前状态。异常发生在某些类型切换期间还可能导致无值状态。

## 动手练习

增加 Cancelled 类型且不给它 code 字段，观察旧访问器能否编译。

<details>
<summary>查看参考思路</summary>

最后的 else 会尝试读取不存在的 code，编译失败。增加明确的 Cancelled 分支，并测试等待到取消的合法转移。

</details>

---

- {% post_link 编程/c++/00-学习路线与实验环境 "返回 00 学习路线与实验环境" %}
- {% post_link 编程/c++/21-范围、视图与惰性计算 "上一篇 21 范围、视图与惰性计算" %}
- {% post_link 编程/c++/23-线程、互斥锁与数据竞争 "下一篇 23 线程、互斥锁与数据竞争" %}
