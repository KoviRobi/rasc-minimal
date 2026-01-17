p=Debug

.PHONY: flash build

build:
	cmake --preset=$p
	cmake --build --preset=$p
	arm-none-eabi-objcopy -Oihex build/$p/minimal.elf ../minimal.ihex

flash: build
	cmake --build --preset=$p --target=flash
