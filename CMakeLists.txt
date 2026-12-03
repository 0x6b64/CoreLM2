cmake_minimum_required(VERSION 3.25)

project(CoreLM VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(CORELM_BUILD_TESTS "Build CoreLM unit tests" ON)

add_library(corelm src/greeting.cpp)
target_include_directories(corelm PUBLIC include)
target_compile_options(corelm PRIVATE -Wall -Wextra -Wpedantic)

add_executable(hello src/main.cpp)
target_link_libraries(hello PRIVATE corelm)
target_compile_options(hello PRIVATE -Wall -Wextra -Wpedantic)

if(CORELM_BUILD_TESTS)
  enable_testing()
  add_subdirectory(tests)
endif()
