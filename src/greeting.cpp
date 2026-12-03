#include "corelm/greeting.hpp"

namespace corelm {

std::string greeting(std::string_view name) {
  std::string result = "Hello, ";
  result += name;
  result += "!";
  return result;
}

}  // namespace corelm
