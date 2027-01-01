cmake_minimum_required(VERSION 3.20)
project(APPNAME C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release)
endif()

set(APP_VERSION "dev" CACHE STRING "Shown by the program; scripts/build.sh sets it")
set(OUR_FLAGS -Wall -Wextra -Wno-unused-function -Wno-missing-field-initializers
    -fno-exceptions -fno-rtti)

# One translation unit: main.cpp includes the other .cpp files. Third-party code
# is listed here as well, each file on its own.
add_executable(APPNAME src/main.cpp)
target_compile_options(APPNAME PRIVATE $<$<COMPILE_LANGUAGE:CXX>:${OUR_FLAGS}>)
target_compile_definitions(APPNAME PRIVATE APP_VERSION="${APP_VERSION}")

# Checks the parts that need no window or sound.
enable_testing()
if(EXISTS ${CMAKE_SOURCE_DIR}/src/tests.cpp)
    add_executable(tests src/tests.cpp)
    target_compile_options(tests PRIVATE ${OUR_FLAGS} -UNDEBUG)   # asserts stay on
    add_test(NAME tests COMMAND tests)
endif()
