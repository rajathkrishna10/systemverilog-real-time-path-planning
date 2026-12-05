`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 01:12:33
// Design Name: 
// Module Name: tb_parallel_neighbor_evaluator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module tb_parallel_neighbor_evaluator;

    logic [3:0] current_x, current_y;
    logic [3:0] goal_x, goal_y;
    logic [7:0] g_cost;
    logic [255:0] obstacle_map;

    logic [3:0] best_x, best_y;
    logic [8:0] best_f_cost;
    logic best_valid;

    parallel_neighbor_evaluator DUT (
        .current_x(current_x),
        .current_y(current_y),
        .goal_x(goal_x),
        .goal_y(goal_y),
        .g_cost(g_cost),
        .obstacle_map(obstacle_map),
        .best_x(best_x),
        .best_y(best_y),
        .best_f_cost(best_f_cost),
        .best_valid(best_valid)
    );

    initial begin

        $display("Starting Parallel Neighbor Evaluator Test");

        // Test 1: Normal movement
        current_x = 4;
        current_y = 4;
        goal_x = 8;
        goal_y = 8;
        g_cost = 10;
        obstacle_map = 256'b0;

        #10;

        if (best_valid)
            $display("TEST 1 PASSED: Valid neighbor selected");
        else
            $display("TEST 1 FAILED");

        // Test 2: All four neighbors blocked
        obstacle_map = 256'b0;
        obstacle_map[4*16+4-16] = 1;
        obstacle_map[4*16+4+16] = 1;
        obstacle_map[4*16+4-1] = 1;
        obstacle_map[4*16+4+1] = 1;

        #10;

        if (!best_valid)
            $display("TEST 2 PASSED: All neighbors blocked");
        else
            $display("TEST 2 FAILED");

        // Test 3: Boundary condition
        current_x = 0;
        current_y = 0;
        goal_x = 5;
        goal_y = 5;
        obstacle_map = 256'b0;

        #10;

        if (best_valid)
            $display("TEST 3 PASSED: Boundary handled");
        else
            $display("TEST 3 FAILED");

        $display("Testbench completed");

        $finish;

    end

endmodule

