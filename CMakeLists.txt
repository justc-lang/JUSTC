# MIT License
#
# Copyright (c) 2025-2027 JustStudio. <https://juststudio.is-a.dev/>
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

cmake_minimum_required(VERSION 3.20)

project(JUSTC)
option(JUSTC_NOLUAU "Disable Luau support" OFF)
option(JUSTC_NOCEREAL "Disable JUSTB support" OFF)

if(MSVC)
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
    add_compile_options(/MT$<$<CONFIG:Debug>:d>)
    add_compile_definitions(NOMINMAX)
endif()

if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    add_compile_options(-fconstexpr-ops-limit=1000000000)
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
    add_compile_options(-fconstexpr-steps=1000000000)
elseif(MSVC)
    add_compile_options(/constexpr:steps1000000000)
endif()

set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(BUILD_SHARED_LIBS OFF CACHE BOOL "")
set(VCPKG_BUILD_SHARED_LIBS OFF CACHE BOOL "")
set(VCPKG_TARGET_TRIPLET x64-windows-static)

include(ProcessorCount)
ProcessorCount(NUM_PROCESSORS)
if(NUM_PROCESSORS EQUAL 0)
    set(NUM_PROCESSORS 1)
endif()
set(CMAKE_BUILD_PARALLEL_LEVEL ${NUM_PROCESSORS})

if(MSVC)
    add_compile_options(/O2 /MP /EHsc)
else()
    add_compile_options(-O3 -pipe)
endif()

if(UNIX AND NOT APPLE)
    set(CMAKE_INSTALL_PREFIX "/usr/local" CACHE PATH "Installation prefix")
endif()

if(JUSTC_NOLUAU)
    add_compile_definitions(JUSTC_NOLUAU)
endif()
if(JUSTC_NOCEREAL)
    add_compile_definitions(JUSTC_NOCEREAL)
endif()

add_compile_definitions(PROMISE_HEADONLY)

include(CheckIPOSupported)
check_ipo_supported(RESULT ipo_supported)
if(ipo_supported)
    set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE TRUE)
endif()

include(FetchContent)

# Cereal v1.3.2
if(NOT JUSTC_NOCEREAL)
    set(BUILD_SANDBOX OFF CACHE BOOL "" FORCE)
    set(CEREAL_BUILD_SANDBOX OFF CACHE BOOL "Disable sandbox examples" FORCE)
    set(CEREAL_BUILD_DOCS OFF CACHE BOOL "Disable documentation" FORCE)
    set(CEREAL_BUILD_TESTS OFF CACHE BOOL "Disable tests" FORCE)
    set(CEREAL_USE_BOOST OFF CACHE BOOL "" FORCE)
    find_package(Cereal QUIET)
    if(NOT Cereal_FOUND)
        message(STATUS "Cereal not found, downloading from GitHub...")
        FetchContent_Declare(
            cereal
            GIT_REPOSITORY https://github.com/USCiLab/cereal.git
            GIT_TAG v1.3.2
        )
        FetchContent_MakeAvailable(cereal)
        set(CEREAL_INCLUDE_DIR ${cereal_SOURCE_DIR}/include)
    else()
        set(CEREAL_INCLUDE_DIR ${Cereal_INCLUDE_DIR})
    endif()
endif()

find_package(cpr QUIET)
set(Boost_USE_STATIC_LIBS ON)
find_package(Boost CONFIG REQUIRED)

# CPR v1.9.8
if(NOT cpr_FOUND)
    message(STATUS "CPR not found in system, building from source...")
    if(CMAKE_VERSION VERSION_GREATER_EQUAL 3.14)
        FetchContent_Declare(cpr
            GIT_REPOSITORY https://github.com/libcpr/cpr.git
            GIT_TAG 3591f20e82338d0a21733045f59accd2d476d84f # v1.9.8
        )

        set(BUILD_CPR_TESTS OFF CACHE BOOL "Disable CPR tests")
        set(CPR_BUILD_TESTS OFF CACHE BOOL "Disable CPR tests")
        set(BUILD_SHARED_LIBS OFF CACHE BOOL "Build static libraries")
        set(CPR_BUILD_TESTS OFF CACHE BOOL "Disable CPR tests")

        FetchContent_MakeAvailable(cpr)
        set(CPR_BUILT_LOCALLY TRUE)
    else()
        message(WARNING "CPR auto-download requires CMake 3.14+. Please install CPR manually.")
        set(CPR_BUILT_LOCALLY FALSE)
    endif()
else()
    message(STATUS "Found system CPR: ${cpr_VERSION}")
endif()

if(NOT Boost_FOUND)
    message(STATUS "Boost not found!")
endif()

# QuickJS CMake v2021.3.27
message(STATUS "Installing QuickJS CMake...")
if(NOT MSVC)
    FetchContent_Declare(quickjscmake
        GIT_REPOSITORY https://github.com/robloach/quickjs-cmake.git
        GIT_TAG 5fff9c4ecc4fa3aa98d4d070c615156cab184cbc # v2021.3.27
    )
    FetchContent_MakeAvailable(quickjscmake)
endif()

if(NOT MSVC)
    # MSVC compatibility for QuickJS - not needed since disabled
endif()

# Luau v0.699
message(STATUS "Installing Luau...")
if(CMAKE_VERSION VERSION_GREATER_EQUAL 3.14 AND NOT JUSTC_NOLUAU)
    FetchContent_Declare(luau
        GIT_REPOSITORY https://github.com/Roblox/luau.git
        GIT_TAG 0.699
    )

    set(LUAU_BUILD_CLI OFF CACHE BOOL "Disable CLI")
    set(LUAU_BUILD_TESTS OFF CACHE BOOL "Disable tests")
    set(LUAU_BUILD_WEB OFF CACHE BOOL "Disable web build")

    FetchContent_MakeAvailable(luau)

    if(luau_POPULATED)
        message(STATUS "Luau successfully configured")

        add_library(luau_lib STATIC
            ${luau_SOURCE_DIR}/Ast/src/Ast.cpp
            ${luau_SOURCE_DIR}/Ast/src/Confusables.cpp
            ${luau_SOURCE_DIR}/Ast/src/Lexer.cpp
            ${luau_SOURCE_DIR}/Ast/src/Location.cpp
            ${luau_SOURCE_DIR}/Ast/src/Parser.cpp
            ${luau_SOURCE_DIR}/Common/src/StringUtils.cpp
            ${luau_SOURCE_DIR}/Ast/src/TimeTrace.cpp
            ${luau_SOURCE_DIR}/Compiler/src/Builtins.cpp
            ${luau_SOURCE_DIR}/Compiler/src/BuiltinFolding.cpp
            ${luau_SOURCE_DIR}/Compiler/src/BytecodeBuilder.cpp
            ${luau_SOURCE_DIR}/Compiler/src/Compiler.cpp
            ${luau_SOURCE_DIR}/Compiler/src/ConstantFolding.cpp
            ${luau_SOURCE_DIR}/Compiler/src/CostModel.cpp
            ${luau_SOURCE_DIR}/Compiler/src/lcode.cpp
            ${luau_SOURCE_DIR}/Compiler/src/TableShape.cpp
            ${luau_SOURCE_DIR}/Compiler/src/ValueTracking.cpp
            ${luau_SOURCE_DIR}/VM/src/lapi.cpp
            ${luau_SOURCE_DIR}/VM/src/laux.cpp
            ${luau_SOURCE_DIR}/VM/src/lbaselib.cpp
            ${luau_SOURCE_DIR}/VM/src/lbitlib.cpp
            ${luau_SOURCE_DIR}/VM/src/lbuiltins.cpp
            ${luau_SOURCE_DIR}/VM/src/lcorolib.cpp
            ${luau_SOURCE_DIR}/VM/src/ldblib.cpp
            ${luau_SOURCE_DIR}/VM/src/ldebug.cpp
            ${luau_SOURCE_DIR}/VM/src/ldo.cpp
            ${luau_SOURCE_DIR}/VM/src/lfunc.cpp
            ${luau_SOURCE_DIR}/VM/src/lgc.cpp
            ${luau_SOURCE_DIR}/VM/src/linit.cpp
            ${luau_SOURCE_DIR}/VM/src/lmathlib.cpp
            ${luau_SOURCE_DIR}/VM/src/lmem.cpp
            ${luau_SOURCE_DIR}/VM/src/lobject.cpp
            ${luau_SOURCE_DIR}/VM/src/loslib.cpp
            ${luau_SOURCE_DIR}/VM/src/lperf.cpp
            ${luau_SOURCE_DIR}/VM/src/lstate.cpp
            ${luau_SOURCE_DIR}/VM/src/lstring.cpp
            ${luau_SOURCE_DIR}/VM/src/lstrlib.cpp
            ${luau_SOURCE_DIR}/VM/src/ltable.cpp
            ${luau_SOURCE_DIR}/VM/src/ltablib.cpp
            ${luau_SOURCE_DIR}/VM/src/ltm.cpp
            ${luau_SOURCE_DIR}/VM/src/ludata.cpp
            ${luau_SOURCE_DIR}/VM/src/lutf8lib.cpp
            ${luau_SOURCE_DIR}/VM/src/lvmexecute.cpp
            ${luau_SOURCE_DIR}/VM/src/lvmload.cpp
            ${luau_SOURCE_DIR}/VM/src/lvmutils.cpp
            ${luau_SOURCE_DIR}/Ast/src/Allocator.cpp
            ${luau_SOURCE_DIR}/Ast/src/Cst.cpp
            ${luau_SOURCE_DIR}/Ast/src/PrettyPrinter.cpp
            ${luau_SOURCE_DIR}/Compiler/src/Types.cpp
            ${luau_SOURCE_DIR}/VM/src/lbuffer.cpp
            ${luau_SOURCE_DIR}/VM/src/lbuflib.cpp
            ${luau_SOURCE_DIR}/VM/src/lgcdebug.cpp
            ${luau_SOURCE_DIR}/VM/src/lnumprint.cpp
            ${luau_SOURCE_DIR}/VM/src/lveclib.cpp
        )

        target_include_directories(luau_lib PUBLIC
            ${luau_SOURCE_DIR}/Ast/include
            ${luau_SOURCE_DIR}/Compiler/include
            ${luau_SOURCE_DIR}/VM/include
            ${luau_SOURCE_DIR}/Common/include
        )

        target_compile_definitions(luau_lib PRIVATE
            LUA_USE_LINUX
            LUAU_FASTCALL
        )

        if(MSVC)
            target_compile_options(luau_lib PRIVATE /W0)
        else()
            target_compile_options(luau_lib PRIVATE -w)
        endif()

        message(STATUS "Luau built from source")
    endif()
elseif(NOT JUSTC_NOLUAU)
    message(WARNING "Please use CMake 3.14+")
endif()

if(UNIX AND NOT APPLE)
    set(ICU_STATIC_ROOT "/usr/local/icu-static")
    
    if(NOT EXISTS "${ICU_STATIC_ROOT}/lib/libicuuc.a")
        message(FATAL_ERROR 
            "Static ICU not found at ${ICU_STATIC_ROOT}. "
            "Run linux/compile.sh which builds ICU from source with -fPIC.")
    endif()
else()
    find_package(ICU REQUIRED COMPONENTS uc i18n data)
endif()

# promise-cpp 556dce7
message(STATUS "Downloading promise-cpp...")
FetchContent_Declare(
    promise_cpp
    GIT_REPOSITORY https://github.com/xhawk18/promise-cpp.git
    GIT_TAG 556dce7183dc76a229e5f6f82bd5e7ef1203bbfd
)
FetchContent_GetProperties(promise_cpp)
if(NOT promise_cpp_POPULATED)
    FetchContent_Populate(promise_cpp)
    set(PROMISE_CPP_INCLUDE_DIR ${promise_cpp_SOURCE_DIR}/include)
endif()
message(STATUS "promise-cpp downloaded to: ${PROMISE_CPP_INCLUDE_DIR}")

# Upa URL v2.6.0
message(STATUS "Installing Upa URL...")
include(FetchContent)
FetchContent_Declare(upa
  GIT_REPOSITORY https://github.com/upa-url/upa.git
  GIT_SHALLOW TRUE
  GIT_TAG v2.6.0
)
FetchContent_MakeAvailable(upa)

include_directories(third-party)

set(CORE_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/core/lexer.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/parser.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/keywords.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/fetch.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/utility.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/import.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/unicode.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/builtins.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/cpptypes.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/numtypes.cpp

    ${CMAKE_CURRENT_SOURCE_DIR}/core/justb.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/compiler/justb.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/loader/justb.cpp

    ${CMAKE_CURRENT_SOURCE_DIR}/core/serializer/json.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/serializer/justo.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/serializer/xml.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/serializer/yaml.cpp

    ${CMAKE_CURRENT_SOURCE_DIR}/core/parser/json.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/parser/justo.cpp
    
    ${CMAKE_CURRENT_SOURCE_DIR}/core/lang/js.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/lang/json.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/lang/luau.cpp

    ${CMAKE_CURRENT_SOURCE_DIR}/core/built-in/http/http.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/built-in/math/math.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/built-in/binary/binary.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/built-in/string/string.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/built-in/window/window.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/built-in/compression/compression.cpp
)

if(MSVC)
    list(REMOVE_ITEM CORE_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/core/lang/js.cpp)
endif()

if(JUSTC_NOLUAU)
    list(REMOVE_ITEM CORE_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/core/lang/luau.cpp)
endif()

add_library(justc_core STATIC ${CORE_SOURCES})

target_include_directories(justc_core PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/core>
)

if(NOT JUSTC_NOCEREAL)
    target_include_directories(justc_core SYSTEM PRIVATE ${CEREAL_INCLUDE_DIR})
endif()

if(NOT JUSTC_NOLUAU)
    target_link_libraries(justc_core PRIVATE luau_lib)
endif()

if(NOT MSVC)
    target_link_libraries(justc_core PRIVATE quickjs cpr)
else()
    target_link_libraries(justc_core PRIVATE cpr::cpr)
endif()
target_include_directories(justc_core SYSTEM PUBLIC ${Boost_INCLUDE_DIRS})

if(UNIX AND NOT APPLE)
    set(ICU_STATIC_ROOT "/usr/local/icu-static")
    
    set(ICUUC_STATIC   "${ICU_STATIC_ROOT}/lib/libicuuc.a")
    set(ICUI18N_STATIC "${ICU_STATIC_ROOT}/lib/libicui18n.a")
    set(ICUDATA_STATIC "${ICU_STATIC_ROOT}/lib/libicudata.a")
    
    foreach(_lib ${ICUUC_STATIC} ${ICUI18N_STATIC} ${ICUDATA_STATIC})
        if(NOT EXISTS "${_lib}")
            message(FATAL_ERROR "Missing static ICU library: ${_lib}")
        endif()
    endforeach()
    
    message(STATUS "Using STATIC ICU from ${ICU_STATIC_ROOT}")
    message(STATUS "  ${ICUUC_STATIC}")
    message(STATUS "  ${ICUI18N_STATIC}")
    message(STATUS "  ${ICUDATA_STATIC}")
    
    target_include_directories(justc_core PRIVATE ${ICU_STATIC_ROOT}/include)
    target_link_libraries(justc_core PRIVATE
        ${ICUI18N_STATIC}
        ${ICUUC_STATIC}
        ${ICUDATA_STATIC}
        stdc++
    )
else()
    target_link_libraries(justc_core PRIVATE ICU::uc ICU::i18n)
endif()

target_link_libraries(justc_core PRIVATE upa::url)

target_include_directories(justc_core PRIVATE ${PROMISE_CPP_INCLUDE_DIR})

if(UNIX AND NOT APPLE)
    find_package(X11 REQUIRED)
    target_link_libraries(justc_core PRIVATE ${X11_LIBRARIES})
    target_include_directories(justc_core PRIVATE ${X11_INCLUDE_DIR})
endif()

find_library(ZSTD_LIB zstd)
find_library(LZ4_LIB lz4)
find_library(SNAPPY_LIB snappy)
find_library(LZMA_LIB lzma)
find_package(ZLIB REQUIRED)
find_package(BZip2 QUIET)
target_link_libraries(justc_core PRIVATE
    ZLIB::ZLIB
)
if(ZSTD_LIB)
    target_link_libraries(justc_core PRIVATE ${ZSTD_LIB})
endif()
if(LZ4_LIB)
    target_link_libraries(justc_core PRIVATE ${LZ4_LIB})
endif()
if(SNAPPY_LIB)
    target_link_libraries(justc_core PRIVATE ${SNAPPY_LIB})
endif()
if(BZIP2_FOUND)
    target_link_libraries(justc_core PRIVATE BZip2::BZip2)
endif()
if(LZMA_LIB)
    target_link_libraries(justc_core PRIVATE ${LZMA_LIB})
endif()

find_package(OpenSSL REQUIRED COMPONENTS Crypto)
target_link_libraries(justc_core PRIVATE
    OpenSSL::Crypto
)

if(MSVC)
    target_include_directories(justc_core PRIVATE 
        ${CMAKE_CURRENT_SOURCE_DIR}/WindowLib
    )

    target_link_libraries(justc_core PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/justcwl.lib
        user32
        kernel32
        gdi32
        shell32
    )
endif()

set(RESOURCE_FILE ${CMAKE_CURRENT_SOURCE_DIR}/icon/resources.rc)

add_library(justc_lib SHARED core/entry/lib.cpp)
if(MSVC)
    if(EXISTS ${RESOURCE_FILE})
        target_sources(justc_lib PRIVATE ${RESOURCE_FILE})
    endif()
endif()
target_compile_definitions(justc_lib PRIVATE JUSTC_BUILD)
target_include_directories(justc_lib PUBLIC core)
if(NOT JUSTC_NOCEREAL)
    target_include_directories(justc_lib SYSTEM PRIVATE ${CEREAL_INCLUDE_DIR})
endif()
target_link_libraries(justc_lib PUBLIC justc_core)

if(NOT MSVC)
    set_target_properties(justc_lib PROPERTIES OUTPUT_NAME "justc")
else()
    set_target_properties(justc_lib PROPERTIES OUTPUT_NAME "libjustc")
endif()

add_executable(justc_cli core/entry/native.cpp)
if(MSVC)
    if(EXISTS ${RESOURCE_FILE})
        target_sources(justc_cli PRIVATE ${RESOURCE_FILE})
    endif()
endif()
if(NOT JUSTC_NOCEREAL)
    target_include_directories(justc_cli SYSTEM PRIVATE ${CEREAL_INCLUDE_DIR})
endif()
target_link_libraries(justc_cli PRIVATE justc_core)
set_target_properties(justc_cli PROPERTIES OUTPUT_NAME "justc")

if(MSVC)
    target_compile_options(justc_core PRIVATE /std:c++20)
    target_compile_options(justc_cli PRIVATE /std:c++20)
    target_compile_options(justc_lib PRIVATE /std:c++20)
else()
    target_compile_options(justc_core PRIVATE -std=c++17)
    target_compile_options(justc_cli PRIVATE -std=c++17)
    target_compile_options(justc_lib PRIVATE -std=c++17)
endif()


find_library(QUADMATH_LIB quadmath)
if(QUADMATH_LIB)
    target_link_libraries(justc_core PRIVATE ${QUADMATH_LIB})
    target_link_libraries(justc_cli PRIVATE ${QUADMATH_LIB})
    target_link_libraries(justc_lib PRIVATE ${QUADMATH_LIB})
    target_compile_definitions(justc_core PRIVATE JUSTC_HAS_QUADMATH=1)
else()
    target_compile_definitions(justc_core PRIVATE JUSTC_HAS_QUADMATH=0)
endif()

set_property(TARGET justc_core PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
set_property(TARGET justc_lib PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
set_property(TARGET justc_cli PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")

install(TARGETS justc_cli RUNTIME DESTINATION bin)
