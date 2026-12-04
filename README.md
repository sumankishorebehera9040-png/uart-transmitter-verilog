# UART TX / RX (Verilog)

Full-duplex UART transceiver with programmable baud rate and 16× oversampling receiver.

## Features
- `uart_tx.v` — FSM (IDLE/START/DATA/STOP), parameterized `CLKS_PER_BIT`
- `uart_rx.v` — 2-flop synchronizer, mid-bit sampling, false-start rejection
- Verified via TX→RX loopback at `CLKS_PER_BIT = 16` (868 for 115200 @ 100 MHz)

## Block Diagram
[TX] --tx_line--> [RX]  (loopback testbench)

## Verification
`make sim` — 5 directed bytes (00, 55, AA, FF, A5) round-tripped, 0 errors.
Waveform: docs/uart_waveform.png

## Run
    make sim
    make wave

## Tools
Icarus Verilog · GTKWave · (linted with Verilator)
