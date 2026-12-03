#include "corelm/greeting.hpp"

#include <gtest/gtest.h>

TEST(GreetingTest, GreetsByName) {
  EXPECT_EQ(corelm::greeting("World"), "Hello, World!");
}

TEST(GreetingTest, HandlesEmptyName) {
  EXPECT_EQ(corelm::greeting(""), "Hello, !");
}
