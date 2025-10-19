# RASC-less minimal example

This is intended as a small example of building for Renesas MCUs without
the usual RASC (most of the time). The configuration.xml and ra_cfg.txt
are still kept to allow using RASC to add FSP peripherals. (Though if
you add non-FSP components e.g. FreeRTOS then you might need to set up
submodules yourself).

It should be usable as a minimal flash-loader using
[comms-ccf](https://github.com/KoviRobi/comms-ccf.git).

To compile just run `make` (here used as a command runner to give the
arguments to CMake).
