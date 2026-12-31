// SPDX-License-Identifier: Apache-2.0
// Linking the standalone test does not pull the runtime's diagnostic library.
// Keep the exact assertions enabled, with the same fatal hook as lifetime.cpp.
#include "seed.cpp"
#include <cstdlib>
[[noreturn]] void assert_impl(const char *what,const char *file,int line) {
    std::fprintf(stderr,"assertion %s at %s line %d\n",what,file,line);
    std::abort();
}
