cmake_minimum_required(VERSION 3.23.0)

set(CMAKE_C_STANDARD 23)
set(CMAKE_CXX_STANDARD 23)

# Project configuration
project(minimal
	VERSION 1.0.0
	LANGUAGES C CXX ASM)

set(CMAKE_EXECUTABLE_SUFFIX ".elf")

add_library(fsp
    third_party/fsp/ra/fsp/src/bsp/cmsis/Device/RENESAS/Source/startup.c
    third_party/fsp/ra/fsp/src/bsp/cmsis/Device/RENESAS/Source/system.c

    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_clocks.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_common.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_delay.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_group_irq.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_guard.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_io.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_irq.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_macl.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_register_protection.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_rom_registers.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_sbrk.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_sdram.c
    third_party/fsp/ra/fsp/src/bsp/mcu/all/bsp_security.c

    third_party/fsp/ra/fsp/src/r_ioport/r_ioport.c
    third_party/fsp/ra/fsp/src/r_qspi/r_qspi.c

    third_party/SEGGER_RTT/RTT/SEGGER_RTT.c

    ra_gen/common_data.c
    ra_gen/hal_data.c
    ra_gen/main.c
    ra_gen/pin_data.c
    ra_gen/vector_data.c
)

add_custom_command(
  TARGET fsp POST_BUILD
  COMMAND ${CMAKE_OBJCOPY} "$<TARGET_FILE:fsp>"
          # Allow overriding __Vectors
          --weaken-symbol=__Vectors
          # Static used in the __Vectors, need to redefine
          --globalize-symbol=g_main_stack
          --weaken-symbol=g_main_stack
  VERBATIM)

target_include_directories(fsp
    SYSTEM PUBLIC
    third_party/CMSIS_6/CMSIS/Core/Include
    third_party/fsp/ra/fsp/inc
    third_party/fsp/ra/fsp/inc/api
    third_party/fsp/ra/fsp/inc/instances
    third_party/SEGGER_RTT
    third_party/SEGGER_RTT/Config
    ra_cfg/driver
    ra_cfg/fsp_cfg
    ra_cfg/fsp_cfg/bsp
    ra_gen
)

# Ignore new warnings added to -Wall for fsp
target_compile_options(fsp PRIVATE $<$<COMPILE_LANGUAGE:CXX>:-Wno-volatile>)

target_compile_definitions(fsp PUBLIC _RA_CORE=CM33 _RA_ORDINAL=1 _RENESAS_RA_
    -DBUFFER_SIZE_UP=256
    -DBUFFER_SIZE_DOWN=256
)

add_executable(${PROJECT_NAME}
    third_party/comms-ccf/comms-ccf/cbor.cpp
    third_party/comms-ccf/comms-ccf/cobs.cpp

    src/vectors.c
    src/hal_entry.cpp
)

target_compile_options(
    ${PROJECT_NAME}
    PRIVATE
    $<$<CONFIG:Debug>:-g3;-Og>
    $<$<CONFIG:Release>:-g3;-O2>
    $<$<CONFIG:MinSizeRel>:-g3;-Os>
    $<$<CONFIG:RelWithDebInfo>:-g3;-O1>
)

target_include_directories(${PROJECT_NAME}
    PRIVATE
    third_party/comms-ccf
    src
)

target_link_directories(${PROJECT_NAME}
    PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/script
)

target_link_libraries(${PROJECT_NAME}
    PRIVATE
    fsp
)

add_custom_command(
    TARGET ${PROJECT_NAME} POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -Obinary $<TARGET_FILE:${PROJECT_NAME}>
        $<TARGET_FILE:${PROJECT_NAME}>.bin
    COMMAND ${CMAKE_OBJDUMP} -xdCS $<TARGET_FILE:${PROJECT_NAME}>
        > $<TARGET_FILE:${PROJECT_NAME}>.dump
)

file(CONFIGURE
    OUTPUT flash.jlink
    CONTENT "\
Device R7FA6M5BH
Speed 40000
If SWD
Connect
LoadFile minimal.elf 0 reset
Exit
")
add_custom_target(flash
    DEPENDS "${CMAKE_CURRENT_BINARY_DIR}/flash.jlink"
    COMMAND JLink -NoGui 1 flash.jlink
    WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
    USES_TERMINAL # Interactive output
)
