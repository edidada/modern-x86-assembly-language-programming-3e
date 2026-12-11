#-----------------------------------------------------------------------------
# CMakeLists.txt
#
# Builds the Linux/NASM source code examples for "Modern X86 Assembly Language
# Programming, 3rd Edition".
#
# Every Linux example lives in ChapterNN/ChNN_MM and ships with a makefile
# that records its machine-code options (CPPCODE) and its extra link
# libraries (for example -lpng).  This file reads that information directly
# so the CMake build stays in sync with the original scripts instead of
# duplicating 84 flag sets.
#
# The four MASM-only examples in Chapter06 (Ch06_01 .. Ch06_04) have no
# makefile and therefore are not part of the Linux build.
#
# Typical usage:
#   cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
#   cmake --build build --parallel
#   ctest --test-dir build --output-on-failure
#
# The AVX-512 examples are labelled "avx512" so they can be skipped on hosts
# whose CPU does not implement AVX-512:
#   ctest --test-dir build --output-on-failure -LE avx512
#-----------------------------------------------------------------------------

cmake_minimum_required(VERSION 3.22)

project(ModX86Asm3e
    DESCRIPTION "Modern X86 Assembly Language Programming 3e - Linux examples"
    LANGUAGES CXX ASM_NASM)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

include(CTest)

find_package(Threads REQUIRED)

# libpng is required by the image-processing examples (makefiles pass -lpng)
find_package(PNG REQUIRED)

set(X86ASM_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/Include)

file(GLOB example_makefiles RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/Chapter*/Ch*/makefile)

set(example_count 0)

foreach(example_makefile ${example_makefiles})

    get_filename_component(example_dir ${example_makefile} DIRECTORY)
    get_filename_component(example_name ${example_dir} NAME)
    set(example_src_dir ${CMAKE_CURRENT_SOURCE_DIR}/${example_dir})

    # Machine-code options from the example makefile, e.g. "-m64 -mavx2 -mfma"
    file(STRINGS ${example_src_dir}/makefile cppcode_line REGEX "^CPPCODE *=")
    string(REGEX REPLACE "^CPPCODE *= *" "" cppcode "${cppcode_line}")
    separate_arguments(example_arch_flags UNIX_COMMAND "${cppcode}")

    # Extra link libraries from the example makefile, e.g. "-lpng"
    file(STRINGS ${example_src_dir}/makefile link_line REGEX "[-]o \\$\\(TARGET\\)")
    string(REGEX MATCHALL "-l[A-Za-z0-9_]+" example_link_flags "${link_line}")

    file(GLOB example_cpp_files ${example_src_dir}/*.cpp)
    file(GLOB example_asm_files ${example_src_dir}/*.s)

    # CMake only maps .asm/.nasm to ASM_NASM automatically, so tell it
    # explicitly that these .s files are NASM sources.
    set_source_files_properties(${example_asm_files} PROPERTIES LANGUAGE ASM_NASM)

    add_executable(${example_name} ${example_cpp_files} ${example_asm_files})

    target_include_directories(${example_name} PRIVATE
        ${example_src_dir}
        ${X86ASM_INCLUDE_DIR})

    foreach(arch_flag ${example_arch_flags})
        target_compile_options(${example_name} PRIVATE
            $<$<COMPILE_LANGUAGE:CXX>:${arch_flag}>)
    endforeach()

    foreach(cxx_flag -O3 -Wall -Wextra -g)
        target_compile_options(${example_name} PRIVATE
            $<$<COMPILE_LANGUAGE:CXX>:${cxx_flag}>)
    endforeach()

    # NASM: -f elf64 already comes from CMake's ASM_NASM platform defaults
    foreach(nasm_flag -g -I${example_src_dir} -I${X86ASM_INCLUDE_DIR})
        target_compile_options(${example_name} PRIVATE
            $<$<COMPILE_LANGUAGE:ASM_NASM>:${nasm_flag}>)
    endforeach()

    target_link_options(${example_name} PRIVATE ${example_arch_flags})
    target_link_libraries(${example_name} PRIVATE Threads::Threads)

    foreach(link_flag ${example_link_flags})
        string(SUBSTRING "${link_flag}" 2 -1 lib_name)
        if(lib_name STREQUAL "png")
            target_link_libraries(${example_name} PRIVATE PNG::PNG)
        else()
            target_link_libraries(${example_name} PRIVATE ${lib_name})
        endif()
    endforeach()

    if(BUILD_TESTING)
        add_test(NAME ${example_name} COMMAND ${example_name})

        # Run from the example directory so relative paths such as
        # "../../Data/TestImageA.png" resolve exactly as they do with the
        # original makefiles and run_chXX.sh scripts.
        set_tests_properties(${example_name} PROPERTIES
            WORKING_DIRECTORY ${example_src_dir}
            TIMEOUT 600)

        if(cppcode MATCHES "avx512")
            set_tests_properties(${example_name} PROPERTIES LABELS avx512)
        else()
            set_tests_properties(${example_name} PROPERTIES LABELS avx2)
        endif()
    endif()

    math(EXPR example_count "${example_count} + 1")

endforeach()

message(STATUS "ModX86Asm3e: configured ${example_count} Linux examples")