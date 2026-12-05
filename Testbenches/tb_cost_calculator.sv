
module tb_cost_calculator;

    logic [3:0] current_x, current_y;
    logic [3:0] goal_x, goal_y;

    logic [7:0] g_cost;
    logic [7:0] h_cost;
    logic [8:0] f_cost;

    integer pass_count;
    integer fail_count;

    cost_calculator DUT (
        .current_x(current_x),
        .current_y(current_y),
        .goal_x(goal_x),
        .goal_y(goal_y),
        .g_cost(g_cost),
        .h_cost(h_cost),
        .f_cost(f_cost)
    );

    initial begin

        pass_count = 0;
        fail_count = 0;

        // TEST 1
        // Current: (3,4), Goal: (8,9)
        // g = 6, h = 10, f = 16

        current_x = 3;
        current_y = 4;
        goal_x = 8;
        goal_y = 9;
        g_cost = 6;

        #10;

        if (h_cost === 10 && f_cost === 16) begin
            $display("TEST 1 PASSED");
            pass_count++;
        end
        else begin
            $display("TEST 1 FAILED");
            fail_count++;
        end

        // TEST 2
        // Current position equals goal

        current_x = 5;
        current_y = 5;
        goal_x = 5;
        goal_y = 5;
        g_cost = 0;

        #10;

        if (h_cost === 0 && f_cost === 0) begin
            $display("TEST 2 PASSED");
            pass_count++;
        end
        else begin
            $display("TEST 2 FAILED");
            fail_count++;
        end

        // TEST 3
        // Maximum Manhattan distance

        current_x = 15;
        current_y = 15;
        goal_x = 0;
        goal_y = 0;
        g_cost = 20;

        #10;

        if (h_cost === 30 && f_cost === 50) begin
            $display("TEST 3 PASSED");
            pass_count++;
        end
        else begin
            $display("TEST 3 FAILED");
            fail_count++;
        end

        // Final report

        $display("-------------------------");
        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);
        $display("-------------------------");

        $finish;

    end

endmodule
