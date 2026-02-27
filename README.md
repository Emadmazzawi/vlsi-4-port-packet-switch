# Four-Port Packet Switch RTL, Verification, and Synthesis

This repository contains the complete RTL implementation, custom object-oriented verification environment, and logic synthesis for a simplified four-port packet switch. It was developed as part of the "Design, Verification and Logical Synthesis for VLSI Circuits" course at Tel Aviv University.

**Authors:** Emad Mazzawi & Idan Marchevsky

## Project Overview
The switch receives incoming data packets on any of its four ports and routes them to target ports based on encoded fields. The project was executed in three major stages: RTL Design, Verification, and Synthesis.

![4-Port Switch Architecture](4port_switch_schematic.png)

### 1. RTL Design Architecture (Stage A)
The hardware is implemented in SystemVerilog.
* **Packet Types:** The switch supports single-destination, multicast, and broadcast packets.
* **Contention Handling:** It utilizes Round-Robin arbitration to manage simultaneous packet arrivals and prevent output contention.
* **Modularity:** The design relies on a Finite State Machine (FSM) to manage packet reception, routing, and transmission.

### 2. Verification Environment (Stage B)
A complete, custom SystemVerilog OOP verification environment was built from scratch without using external libraries like UVM.
* **Constrained-Random Stimulus:** The environment generates legal, randomized packet instances with varied destination bits.
* **Modular Architecture:** The testbench utilizes dedicated Sequencer, Driver, Monitor, and Agent classes to manage stimulus and observation.
* **Automated Checking:** Custom checkers compare expected versus actual outputs to ensure no packets are dropped, duplicated, or corrupted during concurrent multi-port operation.

### 3. Logic Synthesis & Clock Gating Analysis (Stage C)
The RTL was synthesized using Synopsys Fusion Compiler targeting the SAED32nm technology library. A primary focus of this stage was evaluating the impact of Integrated Clock Gating (ICG) on power consumption.
* **Performance Target:** The design successfully met the 100 MHz target frequency (10ns period) with a Worst Negative Slack (WNS) of 0.17 ns.
* **Power Optimization:** Enabling power optimization allowed the synthesis tool to insert 1,036 ICG latches.
* **Dynamic Power Reduction:** Disabling clock gating caused a 20x increase in dynamic power consumption (from 0.37 mW to 7.26 mW).
