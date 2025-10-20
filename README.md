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

Then you can connect JLink to RTT using either
```console
JLink -Device R7FA6M5AH -Speed 40000 -If SWD -AutoConnect 1
```
Or using
```console
JLinkGDBServerCL -Device R7FA6M5AH -Speed 40000 -If SWD
```
and GDB in another window
```console
gdb build/Debug/minimal.elf -ex 'tar ext :2331'
```

Once you have JLink connected to RTT, you can connect to comms-ccf RPC
using RTT:
```console
$ uv run comms-ccf rtt
in>  flash_erase(0, 4096)
out> 0
in>  flash_read(0, 15)
out> b'\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff'
in>  flash_write(0x0000_0000, b'hello, world')
out> 0
in>  flash_read(0, 15)
out> b'hello, world\xff\xff\xff'
```
