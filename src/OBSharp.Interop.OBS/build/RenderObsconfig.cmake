# 用 cmake -P 运行，渲染 libobs 的 obsconfig.h.in，不配置整个 OBS 工程。
# 脚本内部不写死任何仓库路径，模板与输出都必须从外部传入。
# 选项必须写在 -P 之前。
#
# 用法：
#   cmake [-D<名称>=<值> ...] -P <本文件>
#
# 必需参数：
#   OBS_CONFIG_TEMPLATE     obsconfig.h.in 的路径
#   OBS_CONFIG_OUTPUT       输出文件路径（父目录会自动创建）
#
# 可选参数：
#   OBS_DATA_PATH、OBS_PLUGIN_PATH、OBS_PLUGIN_DESTINATION   模板里的资源查找路径，缺省按宿主平台取 OBS 默认值
#   GIO_FOUND、PULSEAUDIO_FOUND、XCB_XINPUT_FOUND、ENABLE_WAYLAND   平台能力开关
#   OBS_RELEASE_CANDIDATE、OBS_BETA   版本号；缺省时按 OBS_VERSION 或 OBS_OBS_STUDIO_ROOT 推断
#   OBS_VERSION            形如 33.0.1 或 33.0.1-rc2 的版本串
#   OBS_OBS_STUDIO_ROOT    obs-studio 源码目录，用于 git describe 推断 rc / beta
#
# 相对路径按调用时的工作目录解析。

cmake_minimum_required(VERSION 3.28)

if(NOT DEFINED OBS_CONFIG_TEMPLATE OR "${OBS_CONFIG_TEMPLATE}" STREQUAL "")
  message(FATAL_ERROR "缺少 OBS_CONFIG_TEMPLATE：请用 -D 传入 obsconfig.h.in 的路径")
endif()

if(NOT DEFINED OBS_CONFIG_OUTPUT OR "${OBS_CONFIG_OUTPUT}" STREQUAL "")
  message(FATAL_ERROR "缺少 OBS_CONFIG_OUTPUT：请用 -D 传入输出文件路径")
endif()

get_filename_component(_RenderTemplate "${OBS_CONFIG_TEMPLATE}" ABSOLUTE)
get_filename_component(_RenderOutput "${OBS_CONFIG_OUTPUT}" ABSOLUTE)
get_filename_component(_RenderOutputDir "${_RenderOutput}" DIRECTORY)

if(NOT EXISTS "${_RenderTemplate}")
  message(FATAL_ERROR "找不到 obsconfig.h.in：${_RenderTemplate}")
endif()

# 平台默认值与 obs-studio 的 cmake/<平台>/defaults.cmake 保持一致。
# 这些值只影响库内部的资源查找路径，不影响公开声明与结构体布局。
if(WIN32)
  if(NOT DEFINED OBS_PLUGIN_DESTINATION)
    set(OBS_PLUGIN_DESTINATION "core")
  endif()
  if(NOT DEFINED OBS_PLUGIN_PATH)
    set(OBS_PLUGIN_PATH "../../lib/core")
  endif()
  if(NOT DEFINED OBS_DATA_PATH)
    set(OBS_DATA_PATH "../../data")
  endif()
elseif(UNIX AND NOT APPLE)
  if(NOT DEFINED OBS_PLUGIN_DESTINATION)
    set(OBS_PLUGIN_DESTINATION "lib/obs-modules")
  endif()
  if(NOT DEFINED OBS_PLUGIN_PATH)
    set(OBS_PLUGIN_PATH "lib/obs-modules/core")
  endif()
  if(NOT DEFINED OBS_DATA_PATH)
    set(OBS_DATA_PATH "share/obs")
  endif()
else()
  message(FATAL_ERROR "该平台没有内置默认值，请用 -D 传入 OBS_DATA_PATH、OBS_PLUGIN_PATH、OBS_PLUGIN_DESTINATION")
endif()

# rc / beta 号：优先用 -D 传入；否则用 OBS_VERSION 或 git describe（与 versionconfig.cmake 同口径）。
set(_RenderVersionString "")
if(NOT DEFINED OBS_RELEASE_CANDIDATE OR NOT DEFINED OBS_BETA)
  if(DEFINED OBS_VERSION AND NOT "${OBS_VERSION}" STREQUAL "")
    set(_RenderVersionString "${OBS_VERSION}")
  elseif(DEFINED OBS_OBS_STUDIO_ROOT AND EXISTS "${OBS_OBS_STUDIO_ROOT}/.git")
    find_package(Git QUIET)
    if(GIT_FOUND)
      execute_process(
        COMMAND "${GIT_EXECUTABLE}" describe --always --tags
        WORKING_DIRECTORY "${OBS_OBS_STUDIO_ROOT}"
        RESULT_VARIABLE _RenderGitResult
        OUTPUT_VARIABLE _RenderVersionString
        ERROR_QUIET
        OUTPUT_STRIP_TRAILING_WHITESPACE
      )
    endif()
  endif()
endif()

if(NOT DEFINED OBS_RELEASE_CANDIDATE)
  set(OBS_RELEASE_CANDIDATE 0)
  if(_RenderVersionString MATCHES "-rc([0-9]+)")
    set(OBS_RELEASE_CANDIDATE "${CMAKE_MATCH_1}")
  endif()
endif()

if(NOT DEFINED OBS_BETA)
  set(OBS_BETA 0)
  if(_RenderVersionString MATCHES "-beta([0-9]+)")
    set(OBS_BETA "${CMAKE_MATCH_1}")
  endif()
endif()

file(MAKE_DIRECTORY "${_RenderOutputDir}")

configure_file("${_RenderTemplate}" "${_RenderOutput}" @ONLY)

message(STATUS "已生成 ${_RenderOutput}")
