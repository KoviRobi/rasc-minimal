set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR arm)

# Adjust the default behavior of the FIND_XXX() commands:
# - Search programs in the host environment
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
# - Search headers and libraries in the target environment
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

# Don't try to execute linked programs
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

set(CMAKE_TOOLCHAIN_PREFIX arm-none-eabi-)

# CMake variables for compiler, assembler, native build system
find_program(CMAKE_ASM_COMPILER NAMES "${CMAKE_TOOLCHAIN_PREFIX}gcc" REQUIRED HINTS ENV ARM_TOOLCHAIN_PATH)
find_program(CMAKE_C_COMPILER NAMES   "${CMAKE_TOOLCHAIN_PREFIX}gcc" REQUIRED HINTS ENV ARM_TOOLCHAIN_PATH)
find_program(CMAKE_CXX_COMPILER NAMES "${CMAKE_TOOLCHAIN_PREFIX}g++" REQUIRED HINTS ENV ARM_TOOLCHAIN_PATH)

set(ALL_FLAGS
    -mfloat-abi=hard -mcpu=cortex-m33 -mfpu=fpv5-sp-d16 -mthumb
    -Wunused -Wuninitialized -Wall -Wextra
    -Wmissing-declarations -Wconversion
    -Wpointer-arith -Wshadow -Wlogical-op
    -Wfloat-equal -fmessage-length=0 -fsigned-char
    -ffunction-sections -fdata-sections
)


string(JOIN " " CMAKE_ASM_FLAGS_INIT ${ALL_FLAGS} -x assembler-with-cpp)
string(JOIN " " CMAKE_C_FLAGS_INIT   ${ALL_FLAGS})
string(JOIN " " CMAKE_CXX_FLAGS_INIT ${ALL_FLAGS} -fno-exceptions)
string(JOIN " " CMAKE_EXE_LINKER_FLAGS_INIT
    ${ALL_FLAGS} -T script/fsp.ld -Wl,--gc-sections -Wl,-Map,%
    --specs=nano.specs -Wl,--print-memory-usage
)

foreach(LANG IN ITEMS ASM C CXX)
    set(CMAKE_${LANG}_DEBUG_FLAGS_INIT "-g;-O2")
    set(CMAKE_${LANG}_RELEASE_FLAGS_INIT "-O2")
    set(CMAKE_${LANG}_MIN_SIZE_RELEASE_FLAGS_INIT "-Os")
    set(CMAKE_${LANG}_RELEASE_WITH_DEBUG_INFO_INIT "-g;-O2")
endforeach()
