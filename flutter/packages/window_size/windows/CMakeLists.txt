cmake_minimum_required(VERSION 3.14)
project(window_size LANGUAGES CXX)

add_library(window_size_plugin SHARED screen_plugin.cpp)
apply_standard_settings(window_size_plugin)
target_compile_definitions(window_size_plugin PRIVATE RUSTVIEWER_SCREEN_PLUGIN)
target_include_directories(window_size_plugin PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(window_size_plugin PRIVATE flutter flutter_wrapper_plugin)
set(window_size_bundled_libraries "" PARENT_SCOPE)
