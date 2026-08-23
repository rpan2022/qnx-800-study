#include <iostream>
#include <string_view>

consteval std::string_view make_greeting() {
    return "Hello QNX SDP 8.0 (C++20)";
}

int main() {
    constexpr auto greeting = make_greeting();
    std::cout << greeting << '\n';
    return 0;
}
