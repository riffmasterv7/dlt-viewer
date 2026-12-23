if(NOT WIN32)
    return()
endif()
message(STATUS "windows/version.cmake ${CMAKE_CURRENT_SOURCE_DIR}")

project(GenerateVersion CXX)

set(QT5_MIN_VERSION_REQ "5.5.1")
set(QT6_MIN_VERSION_REQ "6.2.0")
option(DLT_DOWNLOAD_QT "Download a Windows Qt kit when no installed kit is found" ON)

if(IS_DIRECTORY "$ENV{QTDIR}")
    list(PREPEND CMAKE_PREFIX_PATH "$ENV{QTDIR}")
endif()

set(dlt_qt_components Core Network PrintSupport SerialPort Widgets Concurrent)
find_package(Qt6 "6" QUIET COMPONENTS ${dlt_qt_components})
if(NOT Qt6_FOUND)
    find_package(Qt5 "5" QUIET COMPONENTS ${dlt_qt_components})
endif()
if(NOT Qt6_FOUND AND NOT Qt5_FOUND AND DLT_DOWNLOAD_QT AND NOT IS_DIRECTORY "$ENV{QTDIR}")
    if(TARGET Qt6::Core)
        message(FATAL_ERROR "The Qt 6 installation found by CMake is incomplete. Install the required Qt components (including SerialPort), or configure without that installation on the CMake search path.")
    endif()
    include("${CMAKE_CURRENT_LIST_DIR}/download-qt.cmake")
    dlt_download_windows_qt(dlt_downloaded_qt)
    find_package(Qt6 "6" REQUIRED COMPONENTS ${dlt_qt_components} PATHS "${dlt_downloaded_qt}" NO_DEFAULT_PATH)
endif()

if(Qt6_FOUND)
    set(QT_PREFIX Qt6)
    message(STATUS "Found Qt6 version: ${Qt6Core_VERSION}")
    if(${QT_PREFIX}Core_VERSION VERSION_LESS ${QT6_MIN_VERSION_REQ})
        # Presumably Qt6Core implies all dependent libs too
        message(FATAL_ERROR "Due to SerialPort QT6 minimum version required: ${QT6_MIN_VERSION_REQ}")
    endif()
else()
    if(NOT Qt5_FOUND)
        message(FATAL_ERROR "No compatible Qt installation was found. Set QTDIR to a Qt MSVC development kit with SerialPort, or unset QTDIR and enable DLT_DOWNLOAD_QT.")
    else()
        set(QT_PREFIX Qt5)
        message(STATUS "Found Qt5 version: ${Qt5Core_VERSION}")
        if(${QT_PREFIX}Core_VERSION VERSION_LESS ${QT5_MIN_VERSION_REQ})
            # Presumably Qt5Core implies all dependent libs too
            message(FATAL_ERROR "QT5 minimum version required: ${QT5_MIN_VERSION_REQ}")
        endif()
    endif()
endif()

set(DLT_QT_VERSION "${${QT_PREFIX}Core_VERSION}" CACHE STRING "DLT_QT_VERSION")
get_target_property(DLT_QT_LIBRARY_PATH ${QT_PREFIX}::Core LOCATION)
get_filename_component(DLT_QT_LIB_DIR ${DLT_QT_LIBRARY_PATH} DIRECTORY)

find_package(Git REQUIRED)
execute_process(
    COMMAND ${GIT_EXECUTABLE} rev-list --count --no-merges HEAD
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    OUTPUT_VARIABLE GIT_PATCH_VERSION
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

execute_process(
    COMMAND "${CMAKE_CURRENT_SOURCE_DIR}\\scripts\\windows\\parse_version.bat" "${CMAKE_CURRENT_SOURCE_DIR}\\src\\version.h" PACKAGE_MAJOR_VERSION
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/scripts/windows"
    OUTPUT_VARIABLE DLT_PROJECT_VERSION_MAJOR
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

execute_process(
    COMMAND "${CMAKE_CURRENT_SOURCE_DIR}\\scripts\\windows\\parse_version.bat" "${CMAKE_CURRENT_SOURCE_DIR}\\src\\version.h" PACKAGE_MINOR_VERSION
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/scripts/windows"
    OUTPUT_VARIABLE DLT_PROJECT_VERSION_MINOR
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

execute_process(
    COMMAND "${CMAKE_CURRENT_SOURCE_DIR}\\scripts\\windows\\parse_version.bat" "${CMAKE_CURRENT_SOURCE_DIR}\\src\\version.h" PACKAGE_PATCH_LEVEL
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/scripts/windows"
    OUTPUT_VARIABLE DLT_PROJECT_VERSION_PATCH
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

if(MSVC)
    set(VS_VERSION ${MSVC_TOOLSET_VERSION})
    string(REPLACE "140" "msvc2015" VS_VERSION ${VS_VERSION})
    string(REPLACE "141" "msvc2017" VS_VERSION ${VS_VERSION})
    string(REPLACE "142" "msvc2019" VS_VERSION ${VS_VERSION})
    string(REPLACE "143" "msvc2022" VS_VERSION ${VS_VERSION})
endif()
set(DLT_VERSION_SUFFIX "STABLE-qt${DLT_QT_VERSION}-r${GIT_PATCH_VERSION}_${VS_VERSION}_${CMAKE_CXX_COMPILER_ARCHITECTURE_ID}")
