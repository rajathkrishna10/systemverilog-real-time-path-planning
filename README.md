# Hardware Accelerator for Real-Time Path Planning using SystemVerilog

**A hardware-oriented implementation of the A* search algorithm using SystemVerilog, featuring modular RTL architecture, Manhattan distance heuristic, parallel neighbour evaluation and balanced reduction-tree optimization.**

## Overview

This project explores the design and optimization of a hardware accelerator for grid-based path planning using the A* search algorithm.

The system operates on a 16 × 16 grid consisting of 256 cells and identifies a valid route between a specified starting position and destination while avoiding obstacles.

Developed using SystemVerilog and AMD Xilinx Vivado, the project focuses on algorithm-to-hardware mapping, modular RTL development, functional verification, synthesis and static timing analysis.

The architecture incorporates a balanced minimum-cost reduction tree to improve candidate selection efficiency and investigates the timing challenges associated with hardware-based path planning.
