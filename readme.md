# APB SPI Core

A synthesizable **SPI Master controller with an AMBA APB slave interface**, written in [Verilog / SystemVerilog]. A processor can configure and control SPI transfers through memory-mapped registers over the APB bus.

## Features

- AMBA APB slave interface (PSEL, PENABLE, PWRITE, PADDR, PWDATA, PRDATA, PREADY)
- SPI master supporting all four modes (CPOL/CPHA = 0/1)
- Programmable clock divider for SCLK
- Configurable data width ([8/16/32] bits)
- [TX/RX FIFO, if implemented]
- [Interrupt on transfer complete, if implemented]
- Self-checking testbench

## Block Diagram

![Block diagram](docs/block_diagram.png)

## Directory Structure

```
apb_spi/
├── rtl/     # RTL design files
├── tb/      # Testbench
├── sim/     # Simulation scripts
├── docs/    # Diagrams and waveforms
└── README.md
```

## Interface Signals

| Signal | Direction | Description |
|--------|-----------|-------------|
| PCLK | Input | APB clock |
| PRESETn | Input | Active-low reset |
| PSEL | Input | APB select |
| PENABLE | Input | APB enable |
| PWRITE | Input | Write when high |
| PADDR | Input | Address bus |
| PWDATA | Input | Write data |
| PRDATA | Output | Read data |
| PREADY | Output | Transfer ready |
| SCLK | Output | SPI clock |
| MOSI | Output | Master out, slave in |
| MISO | Input | Master in, slave out |
| SS_N | Output | Slave select (active low) |

## Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | CTRL | R/W | Enable, CPOL, CPHA, start |
| 0x04 | STATUS | R | Busy, done flags |
| 0x08 | CLKDIV | R/W | SPI clock divider |
| 0x0C | TXDATA | W | Transmit data |
| 0x10 | RXDATA | R | Received data |

*(Edit this table to match your design.)*

## How to Run the Simulation

**Using [ModelSim]:**

```bash
cd sim
[your run command, e.g. vsim -do run.do]
```

The testbench prints PASS/FAIL at the end of simulation.

## Simulation Results

![Waveform](docs/waveform.png)

## Tools Used

- Language: [Verilog]
- Simulator: [ModelSim]

## Future Improvements

- Add DMA support
- Add SPI slave mode
- Formal verification

## License

This project is licensed under the MIT License.

## Author

Sarvesh M
sarvesh.m.2703@gmail.com
