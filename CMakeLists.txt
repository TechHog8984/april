cmake_minimum_required(VERSION 3.16)
project(april LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(EMSCRIPTEN)
  include(FetchContent)

  set(BUILD_TOOLS OFF CACHE BOOL "" FORCE)
  set(BUILD_REGRESS OFF CACHE BOOL "" FORCE)
  set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
  set(BUILD_DOC OFF CACHE BOOL "" FORCE)
  set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
  set(ENABLE_BZIP2 OFF CACHE BOOL "" FORCE)
  set(ENABLE_LZMA OFF CACHE BOOL "" FORCE)
  set(ENABLE_ZSTD OFF CACHE BOOL "" FORCE)
  set(ENABLE_OPENSSL OFF CACHE BOOL "" FORCE)
  set(ENABLE_GNUTLS OFF CACHE BOOL "" FORCE)
  set(ENABLE_MBEDTLS OFF CACHE BOOL "" FORCE)
  set(ENABLE_COMMONCRYPTO OFF CACHE BOOL "" FORCE)
  set(ENABLE_WINDOWS_CRYPTO OFF CACHE BOOL "" FORCE)

  FetchContent_Declare(
    libzip
    GIT_REPOSITORY https://github.com/nih-at/libzip.git
    GIT_TAG        v1.11.4
  )
  FetchContent_MakeAvailable(libzip)
else()
  find_package(libzip REQUIRED)
endif()

add_executable(april
    src/cpp/jarloader.cpp
    src/cpp/classreader.cpp
    src/cpp/codegenluau.cpp
    src/cpp/main.cpp)

include_directories(april,
    src/cpp)

target_link_libraries(april PRIVATE
    libzip::zip
)

if(EMSCRIPTEN)
  target_compile_options(april PRIVATE -Os -fno-inline -fno-exceptions -fno-rtti)
  target_link_options(april PRIVATE
    -sSTANDALONE_WASM
    -sALLOW_MEMORY_GROWTH=1
    -Wl,--no-entry
    -sEXPORTED_FUNCTIONS=___wasm_call_ctors,_malloc,_free,_wasm_resetStatic,_wasm_generateLuau,_wasm_generateLuauLen,_wasm_addConstantPatch
    -Os)
  set_target_properties(april PROPERTIES SUFFIX ".wasm")
endif()
