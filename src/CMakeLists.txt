# ---------------------------------------------------------------------------
# Module aggregator.
# Each subdirectory is a self-contained executable module with its own
# CMakeLists.txt, sources and (optional) public headers.
#
# To add a new module:
#   1. Create src/<module-name>/ with CMakeLists.txt + src/ (+ include/)
#   2. Add `add_subdirectory(<module-name>)` below.
# ---------------------------------------------------------------------------

add_subdirectory(hello)
