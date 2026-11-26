cmake_minimum_required(VERSION 3.14)

if("$ENV{RUSTVIEWER_PREBUILT_CORE}" STREQUAL "1")
  return()
endif()

set(features "flutter")
if(NOT "$ENV{RUSTVIEWER_CARGO_FEATURES}" STREQUAL "")
  set(features "$ENV{RUSTVIEWER_CARGO_FEATURES}")
endif()
execute_process(
  COMMAND cargo build --locked --lib -p rustviewer -p dylib_virtual_display
          --features "${features}" --profile "${PROFILE}" --target-dir target
  RESULT_VARIABLE result)
if(NOT "${result}" STREQUAL "0")
  message(FATAL_ERROR "Building the RustViewer core failed (${result})")
endif()
