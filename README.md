# Manchester Communication System

A Verilog implementation of a self-clocking communication system using **IEEE 802.3 Manchester Encoding and Decoding** with **counter-based clock recovery**. The project demonstrates how timing information can be embedded into the data stream, allowing the receiver to reconstruct the transmitted clock without a dedicated clock line.

---

## Features

- IEEE 802.3 Manchester Encoding
- Manchester Decoding
- Counter-Based Clock Recovery
- Self-Clocking Serial Communication
- Synchronizer and Edge Detection
- Serial-to-Parallel Data Reconstruction
- Fully Synthesizable Verilog RTL
- Simulation and Verification in Vivado

---

## Project Structure

```text
manchester-communication-system/
│
├── rtl/
│   ├── master.v
│   ├── slave.v
│   ├── top.v
│   └── tb.v
│
├── docs/
│   ├── Schematic.png
│   └── Waveform.png
│
└── README.md
```

---

## System Architecture

<p align="center">
  <img src="docs/Schematic.png" width="800">
</p>

The system consists of:

### Transmitter (Master)
- Clock Divider
- Manchester Encoder FSM
- Shift Register
- Serial Transmission Logic

### Receiver (Slave)
- Input Synchronizer
- Edge Detector
- Counter-Based Clock Recovery
- Manchester Decoder
- Shift Register and Data Reconstruction

---

## Manchester Encoding

The implementation follows the **IEEE 802.3** convention:

| Data Bit | Manchester Code |
|----------|------------------|
| 0 | High → Low |
| 1 | Low → High |

Example:

```text
Data : 1010

Manchester :
1 -> 01
0 -> 10
1 -> 01
0 -> 10
```

---

## Clock Recovery

The receiver does not receive a dedicated clock signal.

Instead, it:

1. Detects transitions in the Manchester stream.
2. Measures the bit timing using the FPGA system clock.
3. Generates an internal recovered clock.
4. Samples the received waveform at the quarter-bit and three-quarter-bit positions.
5. Decodes the original data.

---

## Receiver Architecture

```text
Manchester RX
      |
      v
+----------------+
| Synchronizer   |
+----------------+
      |
      v
+----------------+
| Edge Detector  |
+----------------+
      |
      v
+----------------+
| Clock Recovery |
+----------------+
      |
      +-------> Recovered Clock
      |
      v
+----------------+
| Decoder        |
+----------------+
      |
      v
+----------------+
| Shift Register |
+----------------+
      |
      v
    Data Out
```

---

## Simulation Results

### Example Test Case

```text
Input Data  : 01011100
Output Data : 01011100
```

The receiver successfully reconstructs the transmitted data and recovers the clock from the Manchester encoded stream.

<p align="center">
  <img src="docs/Waveform.png" width="1000">
</p>

---

## How to Run

### Vivado

1. Create a new RTL project.
2. Add all files inside the `rtl/` directory.
3. Set `tb.v` as the simulation top module.
4. Run Behavioral Simulation.

---

## Files Description

| File | Description |
|------|-------------|
| `master.v` | Manchester transmitter (encoder) |
| `slave.v` | Manchester receiver and clock recovery |
| `top.v` | Top-level module connecting transmitter and receiver |
| `tb.v` | Testbench |

---

## Applications

- Self-clocking serial communication
- RFID and NFC systems
- Custom communication protocols
- FPGA communication experiments
- Clock and Data Recovery (CDR) studies

---

## Future Improvements

- Preamble Detection
- Digital PLL (DPLL) Based Recovery
- CRC Generation and Checking
- Multi-byte Packet Support
- Address and Command Fields
- Multi-node Communication System

---

## Tools Used

- Verilog HDL
- AMD Vivado Simulator
- FPGA Design Methodology

---

## Author

**Tejasswat Rajindu**

---
