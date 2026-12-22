---
title: "C++ 28 · 多文件工程、链接与 CMake"
date: 2026-12-22 10:00:03
categories: [编程, C++]
tags: [C++, 工程实践]
---

当多个源文件都要使用同一个换算函数时，如何安排声明、定义和构建规则？

<!-- more -->

## 从可运行的单文件开始

每个 cpp 文件经过预处理后成为独立翻译单元。声明告诉调用点如何使用函数，定义提供实现。普通具有外部链接的非 inline 函数在同一程序中应有唯一定义。头文件防重复包含只能解决单个翻译单元内部的问题。

先观察下面完整程序，再按后面的文件清单拆分。将名字放入命名空间 units，调用时明确其来源。

## 可运行示例

```cpp
#include <iostream>

namespace units {
    double volts(int millivolts);
}
double units::volts(int millivolts) {
    return millivolts / 1000.0;
}

int main() {
    std::cout << units::volts(3300) << '\n';
}
```

预期输出

```text
3.3
```

## 动手拆成三个文件

创建空目录，在其中保存以下文件。头文件 units.hpp 只负责声明。

```cpp
#ifndef UNITS_HPP
#define UNITS_HPP
namespace units {
    double volts(int millivolts);
}
#endif
```

实现文件 units.cpp 包含自己的头文件，让编译器检查声明与定义是否一致。

```cpp
#include "units.hpp"
double units::volts(int millivolts) {
    return millivolts / 1000.0;
}
```

入口文件 main.cpp 只依赖声明。

```cpp
#include "units.hpp"
#include <iostream>
int main() {
    std::cout << units::volts(3300) << '\n';
}
```

同一目录下的 CMakeLists.txt 定义库、程序及其依赖关系。PUBLIC 表示编译该库和使用该库的目标都要满足此要求。

```cmake
cmake_minimum_required(VERSION 3.16)
project(Voltage LANGUAGES CXX)
add_library(units STATIC units.cpp)
target_compile_features(units PUBLIC cxx_std_20)
target_include_directories(units PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
add_executable(demo main.cpp)
target_link_libraries(demo PRIVATE units)
enable_testing()
add_test(NAME smoke COMMAND demo)
set_tests_properties(smoke PROPERTIES PASS_REGULAR_EXPRESSION "3[.]3")
```

在包含 CMakeLists.txt 的目录执行以下命令。源代码和编译产物分开存放，便于多套构建共存。

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build
./build/demo
(cd build && ctest --output-on-failure)
```

## 动手练习

只编译 main.cpp 并尝试生成程序。为什么头文件存在仍然出现 undefined reference？

<details>
<summary>查看参考思路</summary>

编译器看到声明就能生成调用指令，链接器还需要找到实现。手工构建可使用 g++ -std=c++20 main.cpp units.cpp -o demo。CMake 中通过 target_link_libraries 建立依赖。

</details>

---

- {% post_link 编程/c++/00-学习路线与实验环境 "返回 00 学习路线与实验环境" %}
- {% post_link 编程/c++/27-递归、栈与树的遍历 "上一篇 27 递归、栈与树的遍历" %}
- {% post_link 编程/c++/29-单元测试、断点与运行时检查 "下一篇 29 单元测试、断点与运行时检查" %}
