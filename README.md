# Asynchronous FIFO in Verilog HDL

A parameterized dual-clock FIFO example using binary pointers, Gray-code pointer conversion, and two-flop pointer synchronizers.

## Features
- Independent write and read clock domains.
- Parameterized data width and address width (FIFO depth is `2**ADDR_WIDTH`).
- Gray-coded pointers for clock-domain pointer transfer.
- Two-stage synchronizers for crossing pointer information.
- Full and empty status generation.
- Asynchronous active-low reset.
- Testbench with different write/read clock periods and ordered data checks.

## Repository layout
```text
rtl/        asynchronous_fifo.v
 testbench/ tb_asynchronous_fifo.v
docs/       design notes
```

## Simulation with Icarus Verilog
Run these commands from the repository root:
```sh
iverilog -g2012 -o fifo_sim rtl/asynchronous_fifo.v testbench/tb_asynchronous_fifo.v
vvp fifo_sim
```
The testbench writes four bytes and checks that they are read back in FIFO order. It also creates `fifo.vcd` for GTKWave:
```sh
gtkwave fifo.vcd
```

## Design notes
- The binary pointers address the memory; Gray pointers are used for clock-domain synchronization.
- Each pointer crosses into the opposite clock domain through a two-register synchronizer.
- The full/empty logic uses the synchronized Gray pointer values.
- This is an educational RTL implementation. Before using it in hardware, review reset-domain behavior, constrain CDC paths appropriately, and run additional corner-case and synthesis checks.

## Verification status
The testbench is provided, but this repository version has not yet been simulated in the author's local environment. Add actual simulator output and waveform captures after running the commands above; do not treat expected testbench messages as measured results.

## Tools
- Verilog HDL
- Icarus Verilog (simulation)
- GTKWave (waveform viewing)
- Yosys (optional synthesis)
