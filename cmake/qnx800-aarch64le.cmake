# QNX SDP 8.0 — AArch64 little-endian CMake toolchain (project-local, portable)
#
# Environment resolution order:
#   1. QNX_HOST / QNX_TARGET from environment
#   2. QNX_BASE from environment → derive QNX_HOST / QNX_TARGET
#   3. Default install: %USERPROFILE%\qnx800 (Windows) or $HOME/qnx800 (Linux)
#
# Usage:
#   cmake -B build -DCMAKE_TOOLCHAIN_FILE=cmake/qnx800-aarch64le.cmake -G Ninja

set(CMAKE_SYSTEM_NAME QNX)
set(CMAKE_SYSTEM_VERSION 8.0.0)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# --- Resolve QNX_BASE ---
if(DEFINED ENV{QNX_BASE})
    set(QNX_BASE "$ENV{QNX_BASE}")
elseif(CMAKE_HOST_WIN32 AND DEFINED ENV{USERPROFILE})
    set(QNX_BASE "$ENV{USERPROFILE}/qnx800")
elseif(DEFINED ENV{HOME})
    set(QNX_BASE "$ENV{HOME}/qnx800")
else()
    message(FATAL_ERROR
        "Cannot locate QNX SDP 8.0.\n"
        "Set QNX_BASE environment variable or install to ~/qnx800.\n"
        "Windows: %%QNX_BASE%%\\qnxsdp-env.bat   Linux: source $QNX_BASE/qnxsdp-env.sh")
endif()

# --- Resolve QNX_HOST / QNX_TARGET (env override, else derive from QNX_BASE) ---
if(DEFINED ENV{QNX_HOST})
    set(QNX_HOST "$ENV{QNX_HOST}")
elseif(CMAKE_HOST_WIN32)
    set(QNX_HOST "${QNX_BASE}/host/win64/x86_64")
else()
    set(QNX_HOST "${QNX_BASE}/host/linux/x86_64")
endif()

if(DEFINED ENV{QNX_TARGET})
    set(QNX_TARGET "$ENV{QNX_TARGET}")
else()
    set(QNX_TARGET "${QNX_BASE}/target/qnx")
endif()

# --- Export to process environment (qcc driver requires QNX_HOST/QNX_TARGET) ---
set(ENV{QNX_BASE}   "${QNX_BASE}")
set(ENV{QNX_HOST}   "${QNX_HOST}")
set(ENV{QNX_TARGET} "${QNX_TARGET}")

# --- Validate compiler exists ---
if(CMAKE_HOST_WIN32)
    set(_QNX_CC_EXT ".exe")
else()
    set(_QNX_CC_EXT "")
endif()

if(NOT EXISTS "${QNX_HOST}/usr/bin/ntoaarch64-gcc${_QNX_CC_EXT}")
    message(FATAL_ERROR
        "QNX compiler not found: ${QNX_HOST}/usr/bin/ntoaarch64-gcc${_QNX_CC_EXT}\n"
        "QNX_BASE=${QNX_BASE}\n"
        "Check your QNX SDP installation or set QNX_BASE / QNX_HOST.")
endif()

# --- Compilers (native GCC frontend; qcc/q++ driver deprecated in SDP 8.0) ---
set(CMAKE_C_COMPILER   "${QNX_HOST}/usr/bin/ntoaarch64-gcc${_QNX_CC_EXT}")
set(CMAKE_CXX_COMPILER "${QNX_HOST}/usr/bin/ntoaarch64-g++${_QNX_CC_EXT}")

# --- Target variant flags (native compiler is already target-specific; no -V needed) ---
set(CMAKE_C_FLAGS_INIT             "")
set(CMAKE_CXX_FLAGS_INIT           "")
set(CMAKE_EXE_LINKER_FLAGS_INIT    "")
set(CMAKE_SHARED_LINKER_FLAGS_INIT "")
set(CMAKE_MODULE_LINKER_FLAGS_INIT "")

# --- Cross-compilation search paths ---
set(CMAKE_FIND_ROOT_PATH "${QNX_TARGET}")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# --- QNX compilers are PIE by default; don't let CMake add extra flags ---
set(CMAKE_C_PIE_COMPILE_OPTIONS   "")
set(CMAKE_CXX_PIE_COMPILE_OPTIONS "")
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
