#include <iostream>
#include <string_view>

#include "hello.h"

consteval std::string_view make_greeting() {
    return "Hello QNX SDP 8.0 (C++20)";
}

void say_hello() {
    constexpr auto greeting = make_greeting();
    std::cout << greeting << '\n';
}

int main() {
    say_hello();
    return 0;
}
