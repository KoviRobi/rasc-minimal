p=Debug

.PHONY: all
all:
	cmake --preset=$p
	cmake --build --preset=$p
	cmake --build --preset=$p --target=flash
