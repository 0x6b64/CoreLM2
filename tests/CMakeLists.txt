include(FetchContent)
FetchContent_Declare(
  googletest
  URL https://github.com/google/googletest/archive/refs/tags/v1.15.2.tar.gz
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(googletest)

add_executable(corelm_tests greeting_test.cpp)
target_link_libraries(corelm_tests PRIVATE corelm GTest::gtest_main)

include(GoogleTest)
gtest_discover_tests(corelm_tests)
