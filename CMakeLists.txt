cmake_minimum_required(VERSION 3.20)
project(qnx8_hello LANGUAGES CXX)

# ---------------------------------------------------------------------------
# Global C++ settings (applied to all modules)
# ---------------------------------------------------------------------------
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# All module executables land directly in build/<preset>/ for easy discovery.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})

# ---------------------------------------------------------------------------
# Modules: each subdirectory under src/ is an independent executable module.
# Add new modules here with add_subdirectory(<module-name>).
# ---------------------------------------------------------------------------
add_subdirectory(src)
