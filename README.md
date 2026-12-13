# AXI4-Lite Bus Controller

## Overview

This project focuses on the design and implementation of an AXI4-Lite bus controller using Verilog HDL. The design is developed using Xilinx Vivado and aims to implement a lightweight memory-mapped communication interface based on the AMBA AXI4-Lite protocol.

AXI4-Lite is a simplified version of the AXI4 protocol, commonly used for communication between processors and peripheral devices in FPGA and SoC systems.

## AXI4-Lite Interface

The AXI4-Lite protocol consists of five independent channels:

| Channel | Description |
|---|---|
| AW – Write Address | Transfers the write address |
| W – Write Data | Transfers the write data |
| B – Write Response | Provides the write transaction response |
| AR – Read Address | Transfers the read address |
| R – Read Data | Transfers the read data and response |

Each channel operates independently using the VALID and READY handshake signals to coordinate data transfers.


