# Hardware Accelerator for Real-Time Path Planning using SystemVerilog

A hardware-oriented implementation of the A* search algorithm for grid-based path planning, developed using SystemVerilog and AMD Xilinx Vivado.

## Overview

This project explores the hardware implementation of the A* pathfinding algorithm on a 16×16 grid. It focuses on modular RTL design, parallel neighbour evaluation, heuristic-based cost calculation, and hardware-oriented optimization.

The design uses the Manhattan distance heuristic and a balanced minimum-cost reduction tree to select the next cell for exploration.

The project also includes simulation-based functional verification and Vivado synthesis and timing analysis.

## Key Features

- A* search algorithm for grid-based path planning
- 16×16 grid representation (256 cells)
- Four-directional neighbour exploration
- Manhattan distance heuristic
- Obstacle-aware path planning
- Parallel neighbour evaluation module
- Balanced minimum-cost reduction tree
- Modular SystemVerilog RTL architecture
- Functional verification using SystemVerilog testbenches
- Synthesis and timing analysis using Vivado

## Architecture

The design is organized into modular RTL components:

| Module | Description |
|---|---|
| `astar_controller.sv` | Controls the A* search process and path reconstruction |
| `cost_calculator.sv` | Calculates heuristic and estimated path costs |
| `grid_map_reader.sv` | Reads obstacle information from the grid map |
| `neighbor_generator.sv` | Generates valid neighbouring cell coordinates |
| `parallel_neighbor_evaluator.sv` | Evaluates neighbouring cells in parallel |

**Note:** The standalone parallel neighbour evaluator is a separate module; it is not currently instantiated inside the A* controller.

## Algorithm

The implementation uses the A* evaluation function:

\[
f(n) = g(n) + h(n)
\]

Where:

- `g(n)` is the accumulated cost from the start cell.
- `h(n)` is the estimated remaining cost to the goal.
- `f(n)` is the estimated total path cost.

The Manhattan distance heuristic is:

\[
h(n) = |x_{goal}-x| + |y_{goal}-y|
\]

Movement is restricted to four adjacent directions: up, down, left, and right.

## Optimization

The original minimum-cost selection logic used a sequential scan across the 256 grid cells.

This was replaced with a balanced minimum-cost reduction tree consisting of 256 leaf nodes and 8 reduction levels.

The optimization significantly improved the reported worst negative slack (WNS) and total negative slack (TNS) in Vivado timing analysis.

### Timing Comparison

| Metric | Before Optimization | After Optimization |
|---|---:|---:|
| WNS | -819.608 ns | -25.926 ns |
| TNS | -547,372.096 ns | -20,569.458 ns |
| Failing Endpoints | 5,049 | 4,964 |
| Slice LUTs | 15,796 | 15,744 |
| Slice Registers | 5,244 | 5,205 |

**Important:** A 10 ns clock period (100 MHz target) was used for timing analysis. Timing closure was not achieved; the negative WNS indicates remaining setup timing violations.

## Verification

The project includes simulation testbenches for the A* controller and the parallel neighbour evaluator.

### A* Controller Test Scenarios

1. Open grid pathfinding
2. Obstacle avoidance
3. No available path
4. Start equals goal
5. Blocked start cell
6. Blocked goal cell
7. Grid boundary conditions

The seven scenarios passed on the original controller implementation. They should be rerun against the optimized controller before claiming post-optimization regression success.

### Parallel Neighbour Evaluator Test Scenarios

1. Normal neighbour selection
2. All neighbouring cells blocked
3. Grid boundary handling

All three standalone evaluator test scenarios passed in simulation.

## Tools and Technologies

- **HDL:** SystemVerilog
- **Design and Simulation:** AMD Xilinx Vivado
- **Verification:** SystemVerilog Testbenches and XSim
- **Implementation Focus:** RTL Design, Digital Logic, Hardware Optimization

## Repository Structure

```text
.
├── RTL/
│   ├── astar_controller.sv
│   ├── cost_calculator.sv
│   ├── grid_map_reader.sv
│   ├── neighbor_generator.sv
│   └── parallel_neighbor_evaluator.sv
│
├── Testbenches/
│
├── Verification_Results/
│   ├── Test_1_Open_Grid/
│   ├── Test_2_Obstacle_Avoidance/
│   ├── Test_3_No_Path/
│   ├── Test_4_Start_Equals_Goal/
│   ├── Test_5_Blocked_Start/
│   ├── Test_6_Blocked_Goal/
│   └── Test_7_Grid_Boundary/
│
├── Reports/
│
├── Documentation/
│
└── README.md
```

## Project Status

The modular RTL design, standalone neighbour evaluator verification, baseline A* controller verification, synthesis, and timing analysis have been completed.

Further work includes post-optimization regression verification, timing closure, and additional architectural optimization.

**Implementation scope:** This repository contains an RTL design and simulation/synthesis work. Physical FPGA deployment and hardware-level performance measurements have not been demonstrated.

## Future Improvements

- Complete post-optimization regression verification
- Improve timing performance and reduce critical-path delay
- Explore pipelining and further parallelization
- Optimize resource utilization
- Evaluate implementation on a suitable FPGA platform

## License

This project is currently available for educational and research purposes. A formal open-source license can be added separately.
