
module tb_neighbor_generator;

    logic [3:0] current_x, current_y;

    logic [3:0] up_x, up_y;
    logic [3:0] down_x, down_y;
    logic [3:0] left_x, left_y;
    logic [3:0] right_x, right_y;

    logic up_valid, down_valid;
    logic left_valid, right_valid;

    neighbor_generator DUT (
        .current_x(current_x),
        .current_y(current_y),

        .up_x(up_x), .up_y(up_y),
        .down_x(down_x), .down_y(down_y),
        .left_x(left_x), .left_y(left_y),
        .right_x(right_x), .right_y(right_y),

        .up_valid(up_valid),
        .down_valid(down_valid),
        .left_valid(left_valid),
        .right_valid(right_valid)
    );

    initial begin

        // TEST 1: Centre cell
        current_x = 5;
        current_y = 5;
        #10;

        if (up_valid && down_valid &&
            left_valid && right_valid)
            $display("TEST 1 PASSED");
        else
            $display("TEST 1 FAILED");

        // TEST 2: Top-left corner
        current_x = 0;
        current_y = 0;
        #10;

        if (!up_valid && !left_valid &&
            down_valid && right_valid)
            $display("TEST 2 PASSED");
        else
            $display("TEST 2 FAILED");

        // TEST 3: Bottom-right corner
        current_x = 15;
        current_y = 15;
        #10;

        if (!down_valid && !right_valid &&
            up_valid && left_valid)
            $display("TEST 3 PASSED");
        else
            $display("TEST 3 FAILED");

        $finish;

    end

endmodule
