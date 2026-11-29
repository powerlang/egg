
/*
    Copyright (c) 2024, Javier Pimás.
    See (MIT) license in root directory.
 */

#include <dlfcn.h>
#include <sys/mman.h>
#include <unistd.h>
#include <cstring>


#include "../FFIGlue.h"
#include "../Egg.h"

using namespace Egg;


uintptr_t Egg::FindSymbol(uintptr_t libHandle, char *symbol)
{
    return (uintptr_t)dlsym((void*)libHandle, symbol);
}

uintptr_t Egg::LoaderHandle() {
    return (uintptr_t)dlopen(nullptr, RTLD_LAZY);
}

extern "C" __attribute__((visibility("default"), used)) void egg_flush_icache(void* start, size_t size)
{
    __builtin___clear_cache((char*)start, (char*)start + size);
}

extern "C" __attribute__((visibility("default"), used)) int egg_patch_code(void* address, const void* bytes, size_t size)
{
    auto page = (uintptr_t)sysconf(_SC_PAGESIZE);
    auto start = (uintptr_t)address & ~(page - 1);
    auto end = ((uintptr_t)address + size + page - 1) & ~(page - 1);
    if (mprotect((void*)start, end - start, PROT_READ | PROT_WRITE) != 0)
        return -1;
    std::memcpy(address, bytes, size);
    __builtin___clear_cache((char*)address, (char*)address + size);
    return mprotect((void*)start, end - start, PROT_READ | PROT_EXEC);
}

const char* Egg::PlatformName() {
#if defined(__x86_64__)
    #if defined(__linux__)
        return "x86_64-linux-gnu";
    #elif defined(__APPLE__)
        return "x86_64-darwin";
    #elif defined(_WIN32)
        return "x86_64-win32";
    #else
        return "x86_64-unknown";
    #endif
#elif defined(__aarch64__) || defined(_M_ARM64)
    #if defined(__linux__)
    return "aarch64-linux-gnu";
    #elif defined(__APPLE__)
    return "aarch64-darwin";
    #elif defined(_WIN32)
    return "aarch64-win32";
    #else
    return "aarch64-unknown";
    #endif
#elif defined(__riscv) && __riscv_xlen == 64
    return "riscv64-linux-gnu";
#else
    return "unknown-platform";
#endif
}

uintptr_t Egg::SymbolFinder() {
    return (uintptr_t)dlsym;
}
