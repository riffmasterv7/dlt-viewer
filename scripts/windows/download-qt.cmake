function(dlt_extract_qt_archive package module sha256 destination)
    set(repository "https://download.qt.io/online/qtsdkrepository/windows_x86/desktop/qt6_683/qt6_683")
    set(archive "6.8.3-0-202503201308${module}-Windows-Windows_11_23H2-MSVC2022-Windows-Windows_11_23H2-X86_64.7z")
    set(local_archive "${destination}/${module}.7z")
    message(STATUS "Getting Qt 6.8.3 ${module}")
    file(DOWNLOAD "${repository}/${package}/${archive}" "${local_archive}"
        EXPECTED_HASH "SHA256=${sha256}" TLS_VERIFY ON TIMEOUT 300 STATUS download_status)
    list(GET download_status 0 download_result)
    if(NOT download_result STREQUAL "0")
        list(GET download_status 1 download_error)
        message(FATAL_ERROR "Could not download Qt ${module}: ${download_error}")
    endif()

    execute_process(COMMAND "${CMAKE_COMMAND}" -E tar xf "${local_archive}"
        WORKING_DIRECTORY "${destination}" RESULT_VARIABLE extract_result)
    if(NOT extract_result STREQUAL "0")
        message(FATAL_ERROR "Could not extract ${local_archive}: ${extract_result}")
    endif()
endfunction()

function(dlt_download_windows_qt output)
    if(NOT MSVC OR MSVC_VERSION LESS 1930 OR NOT CMAKE_CXX_COMPILER_ARCHITECTURE_ID STREQUAL "x64")
        message(FATAL_ERROR "Automatic Qt download requires the MSVC 2022 or newer x64 toolchain. Set QTDIR to a Qt kit for your compiler and architecture.")
    endif()

    set(qt_dir "${CMAKE_BINARY_DIR}/_deps/qt-6.8.3-msvc2022-x64")
    file(MAKE_DIRECTORY "${qt_dir}")
    if(NOT EXISTS "${qt_dir}/.complete")
        dlt_extract_qt_archive("qt.qt6.683.win64_msvc2022_64" qtbase
            "41688269fac0565db956c66d9eecae777d16197e0c02cd81b88640c1f5d73d3f" "${qt_dir}")
        dlt_extract_qt_archive("qt.qt6.683.addons.qtserialport.win64_msvc2022_64" qtserialport
            "7a11b8b7d38edc026959a4b115ecec1ffe750a7059c03b40e9f7c99ae95e7b7e" "${qt_dir}")
        file(TOUCH "${qt_dir}/.complete")
    endif()
    set(${output} "${qt_dir}" PARENT_SCOPE)
endfunction()