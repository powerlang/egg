/*
    Step 4: run the nativized __start__ entry. Locate its NativeCode via the
    #__start__ export, mark the machine code executable, set up a frame and
    jump in. __start__ is `^42`, answered to C as the slong 42. This is the
    first nativized code executed by the launcher, with no C++ evaluator
    involved.
*/
#include <catch2/catch.hpp>

#include <cstdint>

#include "Launcher.h"
#include "SegmentPath.h"
#include "FFIGlue.h"

#include <cmath>
#include <csignal>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include <fcntl.h>
#include <sys/wait.h>
#include <unistd.h>

TEST_CASE("running the nativized __start__ returns 42", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.Bootstrapper.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.Bootstrapper");
    launcher.relocate();

    auto result = launcher.run("__start__");
    REQUIRE(result == 42);
}

TEST_CASE("the launcher tests module exports its entries", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("start");
    REQUIRE(result == 42);
}

TEST_CASE("a native send runs once its segment is bound", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("send");
    REQUIRE(result == 42);
}

TEST_CASE("a static send runs a Kernel.LMR replacement", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("sendsToReplacement");
    REQUIRE(result == 1);
}

TEST_CASE("native code allocates in the Kernel space before startUp", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("allocation");
    REQUIRE(result == 3);
}

TEST_CASE("a closure captures the method argument it names", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("capture");
    REQUIRE(result == 3);
}

TEST_CASE("perform: runs the method it finds", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("performAnswer");
    REQUIRE(result == 42);
}

TEST_CASE("a loop condition sees the variable it assigns", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("countsDown");
    REQUIRE(result == 42);
}

TEST_CASE("a send is not inlined as a method of another class", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("storesCharacters");
    REQUIRE(result == 42);
}

TEST_CASE("arguments expanded in the stack reach the method invoked", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("expandsArguments");
    REQUIRE(result == 42);
}

TEST_CASE("inlined andNot: and orNot: negate their last condition", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("negations");
    REQUIRE(result == 3);
}

TEST_CASE("a non-local return returns from the closure's home method", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("nonLocalReturn");
    REQUIRE(result == 12);
}

TEST_CASE("a block in a launcher entry runs and returns to it", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("sumInBlock") == 6);
}

TEST_CASE("a nested block captures a method temporary through its outer block", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("captureThroughBlocks") == 7);
}

TEST_CASE("the native host knows the platform it runs on", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("platformNameSize");
    REQUIRE(result == (int64_t)std::strlen(Egg::PlatformName()));
}

TEST_CASE("SmallInteger arithmetic and nil tests run natively", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"add", 7},
        {"times", 42},
        {"smiTimes", 42},
        {"largeProduct", 503096068},
        {"printsLargeProducts", 58},
        {"modulo", 4},
        {"floatTimesInteger", 10},
        {"answerIfNotNil", 6},
        {"answerIfNilIfNotNil", 7}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("helpers with loops, closures and super sends run natively", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"sumsInLoops", 110},
        {"dividesNegatives", 144},
        {"answersIfNil", 35},
        {"capturesInClosures", 1208},
        {"returnsThroughFrames", 15},
        {"returnsThroughNestedBlocks", 13},
        {"ensuresReturns", 11},
        {"curtailsReturns", 12},
        {"sendsToSuper", 60},
        {"rereadsSlots", 5},
        {"answersFromBranches", 23}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("methods of +Module modules send arithmetic that is not on SmallIntegers", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"sumOverflows", 1},
        {"sumOverflowsOnClassSide", 1},
        {"differenceOverflows", 2},
        {"productOverflows", 4},
        {"multipliesFloats", 10},
        {"comparesFloats", 1},
        {"equatesStrings", 1},
        {"readsMinimum", 1},
        {"shiftsMinimum", -2},
        {"sumsMixedSigns", -2},
        {"sumsNegatives", 5},
        {"subtractsNegatives", 9}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("an assignment to an instance variable answers the value assigned", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("answersAssignments") == 9);
}

TEST_CASE("a block that captures itself prints", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("printsRecursiveBlock") == 1);
}

TEST_CASE("native code allocates arrays and byte arrays", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"newArray", 3},
        {"newBytes", 5}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("globals defined at run time are bound at first use", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"readsLateGlobal", 42},
        {"writesLateGlobal", 7}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("native code looks up method dictionaries and symbol hashes", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"symbolHash", 30916},
        {"methodAt", 1},
        {"methodScan", 9},
        {"tableSize", 64},
        {"tableIndex", 9},
        {"equates", 1},
        {"emptySlot", 1},
        {"valueAt", 1},
        {"lookupKey", 1},
        {"hashFor", 30916},
        {"atIfAbsent", 1},
        {"findFirst", 9}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("an inlined to:by:do: counts up and down by its step", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    REQUIRE(launcher.loaded());
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();

    auto result = launcher.run("toByDo");
    REQUIRE(result == 1040710 + 100602);
}

TEST_CASE("FFI initializes natively and calls C functions", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("callsC") == 1);
}

TEST_CASE("the native host reads the program arguments", "[run]")
{
    const char* argv[] = {"lmr", "egg"};
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.arguments(2, argv);
    launcher.relocate();
    REQUIRE(launcher.run("readsArguments") == 42);
}

TEST_CASE("the start entry loads a module natively and runs its main", "[run]")
{
    const char* argv[] = {"lmr", LMR_SEG_DIR, "Examples.HelloWorld"};
    lmr::Launcher launcher(lmr_test::segPath("LMR.Start.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.Start");
    launcher.arguments(3, argv);
    launcher.relocate();
    REQUIRE(launcher.run("start") == 0);
}

TEST_CASE("the native host reads a whole file", "[run]")
{
    const std::string contents = "egg reads files";
    std::ofstream("launcher-tests-file.txt", std::ios::binary) << contents;
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto result = launcher.run("readsFile");
    std::remove("launcher-tests-file.txt");
    REQUIRE(result == (int64_t)contents.size());
}

TEST_CASE("an image segment loads natively", "[run]")
{
    std::filesystem::copy_file(lmr_test::segPath("Examples.HelloWorld.ems"), "launcher-tests-segment.ems",
                               std::filesystem::copy_options::overwrite_existing);
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto result = launcher.run("loadsSegment");
    std::remove("launcher-tests-segment.ems");
    REQUIRE(result == 42);
}

TEST_CASE("the native host reserves commits and releases memory", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("reservesMemory") == 42);
}

TEST_CASE("native code writes 32-bit integers into bytes", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("writesLongs") == 42);
}

TEST_CASE("bound modules are loaded modules natively", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("findsBoundModules") == 42);
}

TEST_CASE("Kernel os hands out and reuses memory in the heap block", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("allocatesHeap") == 42);
}

TEST_CASE("native memory starts up and allocates beyond the kernel space", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("startsMemory") == 42);
}

TEST_CASE("native memory collects garbage and keeps what survives", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("collectsGarbage") == 42);
}

TEST_CASE("the native host makes memory executable", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("makesExecutable") == 42);
}

TEST_CASE("native code handles a message not understood", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("handlesDnu") == 4);
}

static int statusOfRunning(lmr::Launcher& launcher, const char* entry, const char* log)
{
    std::fflush(nullptr);
    auto child = fork();
    if (child == 0) {
        dup2(open(log, O_WRONLY | O_CREAT | O_TRUNC, 0644), 2);
        launcher.run(entry);
        _exit(0);
    }
    int status = 0;
    waitpid(child, &status, 0);
    return status;
}

TEST_CASE("an unhandled error in a callback terminates with a backtrace", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto status = statusOfRunning(launcher, "leavesDnuUnhandled", "launcher-tests-error.txt");
    std::ifstream file("launcher-tests-error.txt");
    std::string log((std::istreambuf_iterator<char>(file)), std::istreambuf_iterator<char>());
    std::remove("launcher-tests-error.txt");
    REQUIRE(WIFEXITED(status));
    REQUIRE(WEXITSTATUS(status) == 255);
    REQUIRE(log.find("LauncherTestsModule>>leavesDnuUnhandled") != std::string::npos);
}

TEST_CASE("a backtrace of an unhandled error goes through the helpers it fails in", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto status = statusOfRunning(launcher, "leavesDnuUnhandledInHelper", "launcher-tests-error.txt");
    std::ifstream file("launcher-tests-error.txt");
    std::string log((std::istreambuf_iterator<char>(file)), std::istreambuf_iterator<char>());
    std::remove("launcher-tests-error.txt");
    REQUIRE(WIFEXITED(status));
    REQUIRE(WEXITSTATUS(status) == 255);
    REQUIRE(log.find("LauncherTestsModule>>failsWith:") != std::string::npos);
    REQUIRE(log.find("LauncherTestsModule>>leavesDnuUnhandledInHelper") != std::string::npos);
}

TEST_CASE("an unhandled error in a callback that cannot log it stops at a breakpoint", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto status = statusOfRunning(launcher, "leavesDnuUnhandledBeforeStartUp", "launcher-tests-error.txt");
    std::remove("launcher-tests-error.txt");
    REQUIRE(WIFSIGNALED(status));
    REQUIRE(WTERMSIG(status) == SIGTRAP);
}

extern "C" __attribute__((visibility("default"), used)) int64_t lmrTestStackArguments(
    int64_t a1, int64_t a2, int64_t a3, int64_t a4, int64_t a5, int64_t a6,
    int64_t a7, int64_t a8, int32_t a9, int8_t a10, int16_t a11, int64_t a12)
{
    return a1 + 2 * a2 + 3 * a3 + 4 * a4 + 5 * a5 + 6 * a6 + 7 * a7 + 8 * a8
        + 9 * a9 + 10 * a10 + 11 * a11 + 12 * a12;
}

extern "C" __attribute__((visibility("default"), used)) double lmrTestFloatArguments(
    double d1, double d2, double d3, double d4, double d5, double d6, double d7,
    double d8, float f9, double d10, float f11)
{
    return d1 + 2 * d2 + 3 * d3 + 4 * d4 + 5 * d5 + 6 * d6 + 7 * d7 + 8 * d8
        + 9 * f9 + 10 * d10 + 11 * f11;
}

extern "C" __attribute__((visibility("default"), used)) int64_t lmrTestCallBack(
    int64_t (*entry)(), int64_t times)
{
    int64_t sum = 0;
    for (int64_t i = 0; i < times; i++)
        sum += entry();
    return sum;
}

TEST_CASE("memory collects old space, keeping survivors and clearing weak references", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("collectsOldSpace") == 5050);
}

TEST_CASE("memory drops process stacks nothing references", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("dropsUnreferencedStacks") == 1);
}

TEST_CASE("callbacks nest inside callouts and collect garbage there", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("nestsCallbacks") == 5052);
}

TEST_CASE("a young environment survives a collection inside a nested callback", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("keepsEnvironmentAcrossCallbacks") == 5052);
}

TEST_CASE("native callouts pass integers, floats and stack arguments", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"callsOutWithIntegers", 42},
        {"callsOutWithDoubles", 6},
        {"callsOutWithFloats", 10},
        {"passesStackArguments", 450},
        {"passesFloatArguments", 539}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bindFFI();
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("bound modules' extension methods run natively", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("sendsBoundExtension") == 8);
}

TEST_CASE("a loaded segment keeps its references to young imports across collections", "[run]")
{
    std::filesystem::copy_file(lmr_test::segPath("Examples.HelloWorld.ems"), "launcher-tests-segment.ems",
                               std::filesystem::copy_options::overwrite_existing);
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto result = launcher.run("keepsYoungImports");
    std::remove("launcher-tests-segment.ems");
    REQUIRE(result == 42);
}

TEST_CASE("a young object stored into an old one survives young collections", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("keepsYoungStores") == 42);
}

TEST_CASE("values a method keeps across collections survive them", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("keepsSpillsAcrossCollections") == 30);
}

TEST_CASE("a native a method keeps across a collection stays as it was", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("keepsNativesAcrossCollections") == 42);
}

TEST_CASE("values a method with blocks keeps across collections survive them", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("keepsSpillsBesideEnvironment") == 14);
}

TEST_CASE("a method keeps more values across a send than registers hold", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("keepsManySpills") == 210);
}

TEST_CASE("symbols stay identical across bound and loaded segments", "[run]")
{
    std::filesystem::copy_file(lmr_test::segPath("Examples.HelloWorld.ems"), "launcher-tests-segment.ems",
                               std::filesystem::copy_options::overwrite_existing);
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto result = launcher.run("keepsSymbolIdentity");
    std::remove("launcher-tests-segment.ems");
    REQUIRE(result == 42);
}

TEST_CASE("a reified block context answers its arguments", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("reifiesBlockArguments") == 42);
}

TEST_CASE("a backtrace shows dead and native slots as nil", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("hidesSlotsInBacktraces") == 42);
}

TEST_CASE("native code reifies its own stack into contexts", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("reifiesStack") == 42);
}

TEST_CASE("native code copies a string out to C memory", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("copiesStringOut") == 'g');
}

TEST_CASE("native floats compute logarithms and trigonometry through libm", "[run]")
{
    const std::pair<const char*, int64_t> expected[] = {
        {"logarithm", (int64_t)(std::log(1000.0) * 100)},
        {"trigonometry", (int64_t)((std::sin(0.5) + std::cos(0.5) + std::tan(0.5) + std::atan(1.0) + std::exp(1.0)) * 1000)}};
    for (auto& [entry, value] : expected) {
        INFO("entry: " << entry);
        lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
        launcher.bindFFI();
        launcher.bind("LMR.LauncherTests");
        launcher.relocate();
        REQUIRE(launcher.run(entry) == value);
    }
}

TEST_CASE("a nativized callback receives its C arguments", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto second = reinterpret_cast<int64_t (*)(int64_t, int64_t)>(launcher.entry("second:with:"));
    REQUIRE(second(3, 4) == 4);
    REQUIRE(second(4, -5) == -5);
}

TEST_CASE("a nativized callback takes and answers 32-bit ints", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto negated = reinterpret_cast<int (*)(int)>(launcher.entry("negated:"));
    REQUIRE(negated(5) == -5);
    REQUIRE(negated(-7) == 7);
}

TEST_CASE("a nativized callback takes and answers doubles", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    auto identity = reinterpret_cast<double (*)(double)>(launcher.entry("identity:"));
    REQUIRE(identity(2.5) == 2.5);
}

TEST_CASE("a nativized callback answers integers beyond SmallInteger", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("large") == 0x4000000000000000);
}

TEST_CASE("a method reads the frame of its caller", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("readsFrames") == 42);
}

TEST_CASE("a method finds the send site that called it", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("findsSendSites") == 42);
}

TEST_CASE("a method runs its code when its primitive fails", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("runsPrimitiveFailureCode") == 42);
}

TEST_CASE("send sites that cached invalidated code bail out to the method's new code", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("bailsOutOfInvalidatedCode") == 78);
}

TEST_CASE("rebinding a global sends the sites that cached assuming code to the fallback", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("breaksAssumptions") == 78);
}

TEST_CASE("reimporting a global sends the sites that cached assuming code to the fallback", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("breaksImportedAssumptions") == 910);
}

TEST_CASE("a method sets, clears and reads the marks of objects", "[run]")
{
    lmr::Launcher launcher(lmr_test::segPath("LMR.LauncherTests.ems"));
    launcher.bindFFI();
    launcher.bind("LMR.LauncherTests");
    launcher.relocate();
    REQUIRE(launcher.run("setsMarks") == 42);
}
