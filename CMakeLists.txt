#-----------------------------------------------------------------------------
# CMakeLists.txt
#
# Builds the source code examples for "Modern X86 Assembly Language
# Programming, 3rd Edition" on both supported host platforms:
#
#   Windows : MSVC + MASM (.asm sources, /arch:AVX, /arch:AVX2, /arch:AVX512)
#   Linux   : GCC + NASM (.s sources, -mavx, -mavx2 -mfma, -mavx512*)
#
# Every example lives in ChapterNN/ChNN_MM and ships with a Visual Studio
# project (Windows) and/or a makefile (Linux) that records the machine code
# options for that example.  This file reads that information directly so the
# CMake build stays in sync with the original project files instead of
# duplicating 88 flag sets.
#
# Windows-only examples (Chapter06/Ch06_01 .. Ch06_04) have no makefile and
# are therefore built only on Windows.
#
# Typical usage:
#   Windows:
#     cmake -S . -B build -G "Visual Studio 17 2022" -A x64
#     cmake --build build --config Release --parallel
#     ctest --test-dir build -C Release --output-on-failure
#   Linux:
#     cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
#     cmake --build build --parallel
#     ctest --test-dir build --output-on-failure
#
# The AVX-512 examples are labelled "avx512" so they can be skipped on hosts
# whose CPU does not implement AVX-512:
#   ctest --test-dir build -C Release --output-on-failure -LE avx512
#-----------------------------------------------------------------------------

cmake_minimum_required(VERSION 3.22)

if(CMAKE_HOST_WIN32)
    set(X86ASM_ASM_LANGUAGE ASM_MASM)
    set(X86ASM_ASM_EXTENSION asm)
else()
    set(X86ASM_ASM_LANGUAGE ASM_NASM)
    set(X86ASM_ASM_EXTENSION s)
endif()

project(ModX86Asm3e
    DESCRIPTION "Modern X86 Assembly Language Programming 3e examples"
    LANGUAGES CXX ${X86ASM_ASM_LANGUAGE})

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

include(CTest)

find_package(Threads REQUIRED)

if(NOT WIN32)
    # Linux image-processing examples decode PNG files (makefiles pass -lpng)
    find_package(PNG REQUIRED)
endif()

set(X86ASM_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/Include)

if(WIN32)
    # MASM resolves "include <file>" through its include path; the shared
    # .asmh/.inc files live in Include
    set(CMAKE_ASM_MASM_FLAGS "${CMAKE_ASM_MASM_FLAGS} /I\"${X86ASM_INCLUDE_DIR}\"")
endif()

# One project file per example: .vcxproj on Windows, makefile on Linux
if(WIN32)
    file(GLOB example_project_files RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_CURRENT_SOURCE_DIR}/Chapter*/Ch*/*.vcxproj)
else()
    file(GLOB example_project_files RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_CURRENT_SOURCE_DIR}/Chapter*/Ch*/makefile)
endif()

set(example_count 0)

foreach(example_project_file ${example_project_files})

    get_filename_component(example_dir ${example_project_file} DIRECTORY)
    get_filename_component(example_name ${example_dir} NAME)
    set(example_src_dir ${CMAKE_CURRENT_SOURCE_DIR}/${example_dir})
    set(example_project_path ${CMAKE_CURRENT_SOURCE_DIR}/${example_project_file})

    set(example_arch_flags "")
    set(example_needs_avx512 FALSE)

    if(WIN32)
        # Machine-code options from the Release|x64 configuration of the
        # example's Visual Studio project, e.g. AdvancedVectorExtensions2
        file(READ "${example_project_path}" vcxproj_text)
        # XML values contain semicolons (preprocessor definitions); protect them
        # so that each <ItemDefinitionGroup> block stays in one list element
        string(REPLACE ";" "@@SEMI@@" vcxproj_text "${vcxproj_text}")
        set(vcx_isa "")
        string(REPLACE "<ItemDefinitionGroup" ";" vcxproj_groups "${vcxproj_text}")
        foreach(vcxproj_group ${vcxproj_groups})
            if(vcxproj_group MATCHES "Release\\|x64")
                if(vcxproj_group MATCHES "<EnableEnhancedInstructionSet>([^<]+)</EnableEnhancedInstructionSet>")
                    set(vcx_isa "${CMAKE_MATCH_1}")
                endif()
            endif()
        endforeach()

        if(vcx_isa STREQUAL "AdvancedVectorExtensions")
            set(example_arch_flags /arch:AVX)
        elseif(vcx_isa STREQUAL "AdvancedVectorExtensions2")
            set(example_arch_flags /arch:AVX2)
        elseif(vcx_isa STREQUAL "AdvancedVectorExtensions512")
            set(example_arch_flags /arch:AVX512)
            set(example_needs_avx512 TRUE)
        endif()
    else()
        # Machine-code options from the example makefile, e.g. "-m64 -mavx2 -mfma"
        file(STRINGS "${example_src_dir}/makefile" cppcode_line REGEX "^CPPCODE *=")
        string(REGEX REPLACE "^CPPCODE *= *" "" cppcode "${cppcode_line}")
        separate_arguments(example_arch_flags UNIX_COMMAND "${cppcode}")
        if(cppcode MATCHES "avx512")
            set(example_needs_avx512 TRUE)
        endif()
    endif()

    file(GLOB example_cpp_files ${example_src_dir}/*.cpp)
    file(GLOB example_asm_files ${example_src_dir}/*.${X86ASM_ASM_EXTENSION})

    # CMake only maps .asm/.nasm to ASM_NASM automatically, so tell it
    # explicitly that these sources use the platform assembler.
    set_source_files_properties(${example_asm_files} PROPERTIES LANGUAGE ${X86ASM_ASM_LANGUAGE})

    add_executable(${example_name} ${example_cpp_files} ${example_asm_files})

    # Visual Studio: start debugging with the example directory as the working
    # directory so relative paths such as "../../Data/TestImageA.png" work
    set_target_properties(${example_name} PROPERTIES
        VS_DEBUGGER_WORKING_DIRECTORY ${example_src_dir})

    target_include_directories(${example_name} PRIVATE
        ${example_src_dir}
        ${X86ASM_INCLUDE_DIR})

    foreach(arch_flag ${example_arch_flags})
        target_compile_options(${example_name} PRIVATE
            $<$<COMPILE_LANGUAGE:CXX>:${arch_flag}>)
    endforeach()

    if(WIN32)
        # MASM searches only its own include paths for "include <file>"
        foreach(masm_include ${example_src_dir} ${X86ASM_INCLUDE_DIR})
            target_compile_options(${example_name} PRIVATE
                $<$<COMPILE_LANGUAGE:ASM_MASM>:/I${masm_include}>)
        endforeach()

        # CodeView line info for the .asm sources in Debug builds, so the
        # debugger (Visual Studio or CLion's LLDB) can stop on and step
        # through assembly source lines instead of only showing disassembly.
        # Release builds are unaffected.
        target_compile_options(${example_name} PRIVATE
            $<$<AND:$<COMPILE_LANGUAGE:ASM_MASM>,$<CONFIG:Debug>>:/Zi>)
    else()
        foreach(cxx_flag -O3 -Wall -Wextra -g)
            target_compile_options(${example_name} PRIVATE
                $<$<COMPILE_LANGUAGE:CXX>:${cxx_flag}>)
        endforeach()

        # NASM: -f elf64 already comes from CMake's ASM_NASM platform defaults
        foreach(nasm_flag -g -I${example_src_dir} -I${X86ASM_INCLUDE_DIR})
            target_compile_options(${example_name} PRIVATE
                $<$<COMPILE_LANGUAGE:ASM_NASM>:${nasm_flag}>)
        endforeach()
    endif()

    if(example_arch_flags)
        target_link_options(${example_name} PRIVATE ${example_arch_flags})
    endif()

    target_link_libraries(${example_name} PRIVATE Threads::Threads)

    # Extra link libraries recorded in the example makefile, e.g. -lpng
    if(NOT WIN32)
        file(STRINGS "${example_src_dir}/makefile" link_line REGEX "[-]o \\$\\(TARGET\\)")
        string(REGEX MATCHALL "-l[A-Za-z0-9_]+" example_link_flags "${link_line}")

        foreach(link_flag ${example_link_flags})
            string(SUBSTRING "${link_flag}" 2 -1 lib_name)
            if(lib_name STREQUAL "png")
                target_link_libraries(${example_name} PRIVATE PNG::PNG)
            else()
                target_link_libraries(${example_name} PRIVATE ${lib_name})
            endif()
        endforeach()
    endif()

    if(BUILD_TESTING)
        add_test(NAME ${example_name} COMMAND ${example_name})

        # Run from the example directory so relative paths such as
        # "../../Data/TestImageA.png" resolve exactly as they do with the
        # original project files and run scripts.
        set_tests_properties(${example_name} PROPERTIES
            WORKING_DIRECTORY ${example_src_dir}
            TIMEOUT 600)

        if(example_needs_avx512)
            set_tests_properties(${example_name} PROPERTIES LABELS avx512)
        else()
            set_tests_properties(${example_name} PROPERTIES LABELS avx2)
        endif()
    endif()

    math(EXPR example_count "${example_count} + 1")

endforeach()

message(STATUS "ModX86Asm3e: configured ${example_count} examples for ${CMAKE_SYSTEM_NAME}")