module parallel_neighbor_evaluator (

    input logic [3:0] current_x,
    input logic [3:0] current_y,

    input logic [3:0] goal_x,
    input logic [3:0] goal_y,

    input logic [7:0] g_cost,

    input logic [255:0] obstacle_map,

    output logic [3:0] best_x,
    output logic [3:0] best_y,

    output logic [8:0] best_f_cost,

    output logic best_valid

);

    // Neighbor coordinates
    logic [3:0] up_x, up_y;
    logic [3:0] down_x, down_y;
    logic [3:0] left_x, left_y;
    logic [3:0] right_x, right_y;

    // Neighbor validity
    logic up_valid, down_valid;
    logic left_valid, right_valid;

    // Obstacle information
    logic up_obstacle, down_obstacle;
    logic left_obstacle, right_obstacle;

    // Cost information
    logic [7:0] neighbor_g_cost;

    assign neighbor_g_cost = g_cost + 8'd1;
    logic [7:0] up_h, down_h, left_h, right_h;

    logic [8:0] up_f, down_f;
    logic [8:0] left_f, right_f;

    // Generate neighbors
    neighbor_generator NG (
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

    // Four parallel obstacle readers
    grid_map_reader GR_UP (
        .obstacle_map(obstacle_map),
        .x(up_x), .y(up_y),
        .is_obstacle(up_obstacle)
    );

    grid_map_reader GR_DOWN (
        .obstacle_map(obstacle_map),
        .x(down_x), .y(down_y),
        .is_obstacle(down_obstacle)
    );

    grid_map_reader GR_LEFT (
        .obstacle_map(obstacle_map),
        .x(left_x), .y(left_y),
        .is_obstacle(left_obstacle)
    );

    grid_map_reader GR_RIGHT (
        .obstacle_map(obstacle_map),
        .x(right_x), .y(right_y),
        .is_obstacle(right_obstacle)
    );

    // Four parallel cost calculators
    cost_calculator CC_UP (
        .current_x(up_x), .current_y(up_y),
        .goal_x(goal_x), .goal_y(goal_y),
        .g_cost(neighbor_g_cost),
        .h_cost(up_h), .f_cost(up_f)
    );

    cost_calculator CC_DOWN (
        .current_x(down_x), .current_y(down_y),
        .goal_x(goal_x), .goal_y(goal_y),
        .g_cost(neighbor_g_cost),
        .h_cost(down_h), .f_cost(down_f)
    );

    cost_calculator CC_LEFT (
        .current_x(left_x), .current_y(left_y),
        .goal_x(goal_x), .goal_y(goal_y),
        .g_cost(neighbor_g_cost),
        .h_cost(left_h), .f_cost(left_f)
    );

    cost_calculator CC_RIGHT (
        .current_x(right_x), .current_y(right_y),
        .goal_x(goal_x), .goal_y(goal_y),
        .g_cost(neighbor_g_cost),
        .h_cost(right_h), .f_cost(right_f)
    );

    // Select lowest-cost valid neighbor
    always_comb begin

        best_x = current_x;
        best_y = current_y;

        best_f_cost = 9'h1FF;
        best_valid = 0;

        if (up_valid && !up_obstacle && up_f < best_f_cost) begin
            best_x = up_x;
            best_y = up_y;
            best_f_cost = up_f;
            best_valid = 1;
        end

        if (down_valid && !down_obstacle && down_f < best_f_cost) begin
            best_x = down_x;
            best_y = down_y;
            best_f_cost = down_f;
            best_valid = 1;
        end

        if (left_valid && !left_obstacle && left_f < best_f_cost) begin
            best_x = left_x;
            best_y = left_y;
            best_f_cost = left_f;
            best_valid = 1;
        end

        if (right_valid && !right_obstacle && right_f < best_f_cost) begin
            best_x = right_x;
            best_y = right_y;
            best_f_cost = right_f;
            best_valid = 1;
        end

    end

endmodule
