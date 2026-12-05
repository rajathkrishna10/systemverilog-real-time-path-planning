
`timescale 1ns / 1ps

module tb_astar_controller;

    logic clk, reset, start;
    logic [3:0] start_x, start_y;
    logic [3:0] goal_x, goal_y;
    logic [255:0] obstacle_map;

    logic busy, done, path_found;
    logic [255:0] path_map;

    integer cycle_count;
    integer path_cell_count;
    integer k;

    astar_controller DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .start_x(start_x),
        .start_y(start_y),
        .goal_x(goal_x),
        .goal_y(goal_y),
        .obstacle_map(obstacle_map),
        .busy(busy),
        .done(done),
        .path_found(path_found),
        .path_map(path_map)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        start = 0;

        // Opposite corners of the 16x16 grid
        start_x = 4'd0;
        start_y = 4'd0;
        goal_x  = 4'd15;
        goal_y  = 4'd15;

        obstacle_map = 256'd0;

        // Reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset = 0;

        // Start search
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        // Wait for completion
        for (cycle_count = 0;
             cycle_count < 5000 && !done;
             cycle_count = cycle_count + 1) begin
            @(posedge clk);
        end

        #1;

        // Count path cells
        path_cell_count = 0;
        for (k = 0; k < 256; k = k + 1) begin
            if (path_map[k])
                path_cell_count = path_cell_count + 1;
        end

        // Display results
        $display("--------------------------------");
        $display("TEST 7: GRID BOUNDARY CONDITIONS");
        $display("Done = %b", done);
        $display("Path Found = %b", path_found);
        $display("Busy = %b", busy);
        $display("Path Start Cell = %b", path_map[0]);
        $display("Path Goal Cell = %b", path_map[255]);
        $display("Total Path Cells = %0d", path_cell_count);

        if (done && path_found && !busy &&
            path_map[0] && path_map[255] &&
            path_cell_count == 31) begin
            $display("TEST 7 PASSED");
        end
        else begin
            $display("TEST 7 FAILED");
        end

        $display("--------------------------------");
        $finish;
    end

endmodule






