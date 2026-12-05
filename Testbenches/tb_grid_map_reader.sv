
module tb_grid_map_reader;

    logic [255:0] obstacle_map;
    logic [3:0] x, y;
    logic is_obstacle;

    integer pass_count;
    integer fail_count;

    grid_map_reader DUT (
        .obstacle_map(obstacle_map),
        .x(x),
        .y(y),
        .is_obstacle(is_obstacle)
    );

    initial begin

        pass_count = 0;
        fail_count = 0;

        // Initialize grid
        obstacle_map = 256'b0;

        // Place obstacles
        obstacle_map[35] = 1'b1;
        obstacle_map[100] = 1'b1;

        // TEST 1: Obstacle at (3,2)
        x = 3;
        y = 2;
        #10;

        if (is_obstacle === 1'b1) begin
            $display("TEST 1 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 1 FAILED");
            fail_count = fail_count + 1;
        end

        // TEST 2: Free cell at (4,2)
        x = 4;
        y = 2;
        #10;

        if (is_obstacle === 1'b0) begin
            $display("TEST 2 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 2 FAILED");
            fail_count = fail_count + 1;
        end

        // TEST 3: Obstacle at (4,6)
        x = 4;
        y = 6;
        #10;

        if (is_obstacle === 1'b1) begin
            $display("TEST 3 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 3 FAILED");
            fail_count = fail_count + 1;
        end

        // Final report
        $display("-------------------------");
        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);
        $display("-------------------------");

        $finish;

    end

endmodule
