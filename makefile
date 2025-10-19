p=Debug

.PHONY: all
all:
	cmake \
	    -G Ninja \
	    -B build/$p \
	    -DCMAKE_TOOLCHAIN_FILE=cmake/gcc.cmake \
	    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
	    -DCMAKE_BUILD_TYPE=$p
	cmake --build build/$p
