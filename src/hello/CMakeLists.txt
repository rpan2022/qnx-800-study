# ---------------------------------------------------------------------------
# hello module — C++20 consteval greeting demo.
# Produces: hello (ELF64 PIE, no .exe suffix on QNX)
# ---------------------------------------------------------------------------

add_executable(hello
    src/hello.cpp
    include/hello.h
)

target_include_directories(hello PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)
