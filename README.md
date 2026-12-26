# UART TX in Verilog

FSM-based UART transmitter implementing the 8N1 protocol. Simulated & waveform-verified on EDA Playground (Icarus Verilog).

## Features
- **8N1 Format**: 8 data bits, no parity, 1 stop bit.
- **LSB-First Transmission**: Standard UART bit ordering.
- **Configurable Baud Rate**: Controlled via `CLK_DIV` parameter.
- **Handshake**: `tx_done` flag asserts when a byte is fully transmitted.

## FSM States
| State | Action |
|-------|--------|
| `IDLE` | Wait for `tx_start` pulse. |
| `START` | Drive `tx_pin` LOW for 1 bit period. |
| `DATA` | Shift out `tx_data[0]` to `tx_data[7]`, LSB first. |
| `STOP` | Drive `tx_pin` HIGH for 1 bit period, assert `tx_done`. |

## Waveform Verification
Testbench transmits ASCII 'A' (`0x41`) followed by 'B' (`0x42`).
![UART TX Waveform](uart_tx_waveform.png)
*Note: `tx_pin` shows Start bit (LOW) → 8 Data bits → Stop bit (HIGH).*

## How to run
```bash
iverilog -o sim uart_tx.v && vvp sim && gtkwave uart_tx.vcd
