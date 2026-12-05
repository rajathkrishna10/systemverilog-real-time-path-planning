
module neighbor_generator (

    input logic [3:0] current_x,
    input logic [3:0] current_y,

    output logic [3:0] up_x,
    output logic [3:0] up_y,

    output logic [3:0] down_x,
    output logic [3:0] down_y,

    output logic [3:0] left_x,
    output logic [3:0] left_y,

    output logic [3:0] right_x,
    output logic [3:0] right_y,

    output logic up_valid,
    output logic down_valid,
    output logic left_valid,
    output logic right_valid

);

    always_comb begin

        // Default coordinates
        up_x = current_x;
        up_y = current_y;

        down_x = current_x;
        down_y = current_y;

        left_x = current_x;
        left_y = current_y;

        right_x = current_x;
        right_y = current_y;

        // Default validity
        up_valid = 0;
        down_valid = 0;
        left_valid = 0;
        right_valid = 0;

        // UP
        if (current_y > 0) begin
            up_y = current_y - 1;
            up_valid = 1;
        end

        // DOWN
        if (current_y < 15) begin
            down_y = current_y + 1;
            down_valid = 1;
        end

        // LEFT
        if (current_x > 0) begin
            left_x = current_x - 1;
            left_valid = 1;
        end

        // RIGHT
        if (current_x < 15) begin
            right_x = current_x + 1;
            right_valid = 1;
        end

    end

endmodule
