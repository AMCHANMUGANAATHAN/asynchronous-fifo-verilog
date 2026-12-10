# Asynchronous FIFO design notes

## Architecture
The FIFO uses separate write and read clocks. Binary pointers are used for memory addressing. Gray-code versions of the pointers cross clock domains through two-stage synchronizers.

## Pointer width
For an address width of `N`, the memory depth is `2**N` and each pointer is `N+1` bits. The additional bit distinguishes wraparound and supports full/empty detection.

## Important verification scenarios to add
- Reset assertion and release.
- Single write and single read.
- Simultaneous read and write.
- Fill to full and verify a blocked write.
- Drain to empty and verify a blocked read.
- Pointer wraparound over multiple FIFO cycles.
- Different clock ratios and phase relationships.

## Implementation caution
This initial teaching implementation should receive a thorough review and expanded verification before being represented as production-ready CDC RTL. In particular, check parameter constraints (`ADDR_WIDTH >= 2`), reset strategy, full-flag timing, and tool-specific CDC/synthesis behavior.
