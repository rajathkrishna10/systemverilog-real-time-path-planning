`timescale 1ns / 1ps

module astar_controller (

    input  logic clk,
    input  logic reset,
    input  logic start,

    input  logic [3:0] start_x,
    input  logic [3:0] start_y,

    input  logic [3:0] goal_x,
    input  logic [3:0] goal_y,

    input  logic [255:0] obstacle_map,

    output logic busy,
    output logic done,
    output logic path_found,

    output logic [255:0] path_map

);

    // ============================================================
    // A* SEARCH MEMORY
    // ============================================================

    logic [255:0] open_set;
    logic [255:0] closed_set;

    logic [8:0] g_score [0:255];
    logic [7:0] parent [0:255];

    // ============================================================
    // GRID INDEXING
    // ============================================================

    logic [7:0] start_index;
    logic [7:0] goal_index;
    logic [7:0] current_index;

    // ============================================================
    // A* COST CALCULATION
    // ============================================================

    logic [8:0] current_f_cost;
    logic [8:0] minimum_f_cost;

    logic [7:0] minimum_index;
    logic minimum_found;

    logic [8:0] tentative_g;

    // ============================================================
    // NEIGHBOR INFORMATION
    // ============================================================

    logic [3:0] up_x, up_y;
    logic [3:0] down_x, down_y;
    logic [3:0] left_x, left_y;
    logic [3:0] right_x, right_y;

    logic up_valid, down_valid;
    logic left_valid, right_valid;

    logic up_obstacle, down_obstacle;
    logic left_obstacle, right_obstacle;

    logic [7:0] up_index;
    logic [7:0] down_index;
    logic [7:0] left_index;
    logic [7:0] right_index;

    logic [3:0] current_x;
    logic [3:0] current_y;

    logic [7:0] neighbor_index;

    // ============================================================
    // PATH RECONSTRUCTION
    // ============================================================

    logic [7:0] reconstruction_index;
    logic [8:0] reconstruction_count;

    // ============================================================
    // CONTROLLER STATES
    // ============================================================

    typedef enum logic [2:0] {
        IDLE,
        SEARCH,
        EXPAND,
        RECONSTRUCT,
        FINISHED,
        FAILED
    } state_t;

    state_t state;

    // ============================================================
    // BALANCED MINIMUM-COST REDUCTION TREE
    // 256 leaves + 255 internal nodes
    // ============================================================

    logic [8:0] min_cost_tree [1:511];
    logic [7:0] min_index_tree [1:511];
    logic       min_valid_tree [1:511];

    integer j;

    generate
        for (genvar k = 0; k < 256; k = k + 1) begin : COST_LEAVES

            localparam logic [3:0] CELL_X = k % 16;
            localparam logic [3:0] CELL_Y = k / 16;

            wire [4:0] dx;
            wire [4:0] dy;

            assign dx = (goal_x >= CELL_X) ?
                        (goal_x - CELL_X) : (CELL_X - goal_x);

            assign dy = (goal_y >= CELL_Y) ?
                        (goal_y - CELL_Y) : (CELL_Y - goal_y);

            assign min_valid_tree[256+k] = open_set[k];
            assign min_cost_tree[256+k] = g_score[k] + dx + dy;
            assign min_index_tree[256+k] = k;

        end
    endgenerate

    generate
        for (genvar n = 1; n < 256; n = n + 1) begin : MIN_TREE

            wire left_valid;
            wire right_valid;
            wire choose_left;

            assign left_valid  = min_valid_tree[2*n];
            assign right_valid = min_valid_tree[2*n+1];

            assign choose_left = left_valid &&
                (!right_valid ||
                 (min_cost_tree[2*n] <= min_cost_tree[2*n+1]));

            assign min_valid_tree[n] = left_valid || right_valid;

            assign min_cost_tree[n] = choose_left ?
                min_cost_tree[2*n] : min_cost_tree[2*n+1];

            assign min_index_tree[n] = choose_left ?
                min_index_tree[2*n] : min_index_tree[2*n+1];

        end
    endgenerate

    assign minimum_f_cost = min_cost_tree[1];
    assign minimum_index  = min_index_tree[1];
    assign minimum_found  = min_valid_tree[1];

    // ============================================================
    // GRID INDEX ASSIGNMENTS
    // ============================================================

    assign start_index = {start_y, start_x};
    assign goal_index  = {goal_y, goal_x};

    assign current_x = current_index[3:0];
    assign current_y = current_index[7:4];

    // ============================================================
    // NEIGHBOR GENERATOR
    // ============================================================

    neighbor_generator NEIGHBOR_UNIT (

        .current_x(current_x),
        .current_y(current_y),

        .up_x(up_x),
        .up_y(up_y),

        .down_x(down_x),
        .down_y(down_y),

        .left_x(left_x),
        .left_y(left_y),

        .right_x(right_x),
        .right_y(right_y),

        .up_valid(up_valid),
        .down_valid(down_valid),

        .left_valid(left_valid),
        .right_valid(right_valid)

    );

    assign up_index    = {up_y, up_x};
    assign down_index  = {down_y, down_x};
    assign left_index  = {left_y, left_x};
    assign right_index = {right_y, right_x};

    // ============================================================
    // GRID MAP READERS
    // ============================================================

    grid_map_reader UP_READER (

        .obstacle_map(obstacle_map),
        .x(up_x),
        .y(up_y),
        .is_obstacle(up_obstacle)

    );

    grid_map_reader DOWN_READER (

        .obstacle_map(obstacle_map),
        .x(down_x),
        .y(down_y),
        .is_obstacle(down_obstacle)

    );

    grid_map_reader LEFT_READER (

        .obstacle_map(obstacle_map),
        .x(left_x),
        .y(left_y),
        .is_obstacle(left_obstacle)

    );

    grid_map_reader RIGHT_READER (

        .obstacle_map(obstacle_map),
        .x(right_x),
        .y(right_y),
        .is_obstacle(right_obstacle)

    );

    // ============================================================
    // TENTATIVE G SCORE
    // ============================================================

    assign tentative_g = g_score[current_index] + 9'd1;

    // ============================================================
    // A* CONTROLLER FSM
    // ============================================================

    always_ff @(posedge clk) begin

        if (reset) begin

            state <= IDLE;

            busy <= 1'b0;
            done <= 1'b0;
            path_found <= 1'b0;

            path_map <= 256'b0;

            open_set <= 256'b0;
            closed_set <= 256'b0;

            current_index <= 8'd0;

            reconstruction_index <= 8'd0;
            reconstruction_count <= 9'd0;

            for (j = 0; j < 256; j = j + 1) begin

                g_score[j] <= 9'h1FF;
                parent[j] <= 8'd0;

            end

        end

        else begin

            case (state)

                // ------------------------------------------------
                // IDLE
                // ------------------------------------------------

                IDLE: begin

                    busy <= 1'b0;

                    if (start) begin

                        done <= 1'b0;
                        path_found <= 1'b0;

                        path_map <= 256'b0;

                        closed_set <= 256'b0;
                        open_set <= 256'b0;

                        for (j = 0; j < 256; j = j + 1) begin

                            g_score[j] <= 9'h1FF;
                            parent[j] <= 8'd0;

                        end

                        if (obstacle_map[start_index] ||
                            obstacle_map[goal_index]) begin

                            state <= FAILED;
                            done <= 1'b1;

                        end

                        else if (start_index == goal_index) begin

                            path_map[start_index] <= 1'b1;

                            path_found <= 1'b1;
                            done <= 1'b1;

                            state <= FINISHED;

                        end

                        else begin

                            g_score[start_index] <= 9'd0;

                            open_set[start_index] <= 1'b1;

                            busy <= 1'b1;

                            state <= SEARCH;

                        end

                    end

                end

                // ------------------------------------------------
                // SEARCH
                // ------------------------------------------------

                SEARCH: begin

                    if (!minimum_found) begin

                        state <= FAILED;

                        done <= 1'b1;
                        busy <= 1'b0;

                    end

                    else begin

                        current_index <= minimum_index;

                        open_set[minimum_index] <= 1'b0;
                        closed_set[minimum_index] <= 1'b1;

                        if (minimum_index == goal_index) begin

                            reconstruction_index <= minimum_index;
                            reconstruction_count <= 9'd0;

                            state <= RECONSTRUCT;

                        end

                        else begin

                            state <= EXPAND;

                        end

                    end

                end

                // ------------------------------------------------
                // EXPAND
                // ------------------------------------------------

                EXPAND: begin

                    // UP
                    if (up_valid && !up_obstacle &&
                        !closed_set[up_index] &&
                        tentative_g < g_score[up_index]) begin

                        g_score[up_index] <= tentative_g;
                        parent[up_index] <= current_index;
                        open_set[up_index] <= 1'b1;

                    end

                    // DOWN
                    if (down_valid && !down_obstacle &&
                        !closed_set[down_index] &&
                        tentative_g < g_score[down_index]) begin

                        g_score[down_index] <= tentative_g;
                        parent[down_index] <= current_index;
                        open_set[down_index] <= 1'b1;

                    end

                    // LEFT
                    if (left_valid && !left_obstacle &&
                        !closed_set[left_index] &&
                        tentative_g < g_score[left_index]) begin

                        g_score[left_index] <= tentative_g;
                        parent[left_index] <= current_index;
                        open_set[left_index] <= 1'b1;

                    end

                    // RIGHT
                    if (right_valid && !right_obstacle &&
                        !closed_set[right_index] &&
                        tentative_g < g_score[right_index]) begin

                        g_score[right_index] <= tentative_g;
                        parent[right_index] <= current_index;
                        open_set[right_index] <= 1'b1;

                    end

                    state <= SEARCH;

                end

                // ------------------------------------------------
                // PATH RECONSTRUCTION
                // ------------------------------------------------

                RECONSTRUCT: begin

                    path_map[reconstruction_index] <= 1'b1;

                    if (reconstruction_index == start_index) begin

                        path_found <= 1'b1;
                        done <= 1'b1;
                        busy <= 1'b0;

                        state <= FINISHED;

                    end

                    else if (reconstruction_count >= 9'd255) begin

                        path_found <= 1'b0;
                        done <= 1'b1;
                        busy <= 1'b0;

                        state <= FAILED;

                    end

                    else begin

                        reconstruction_index <=
                            parent[reconstruction_index];

                        reconstruction_count <=
                            reconstruction_count + 1'b1;

                    end

                end

                // ------------------------------------------------
                // FINISHED
                // ------------------------------------------------

                FINISHED: begin

                    busy <= 1'b0;
                    done <= 1'b1;

                    state <= FINISHED;

                end

                // ------------------------------------------------
                // FAILED
                // ------------------------------------------------

                FAILED: begin

                    busy <= 1'b0;
                    done <= 1'b1;
                    path_found <= 1'b0;

                    state <= FAILED;

                end

                // ------------------------------------------------
                // DEFAULT
                // ------------------------------------------------

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule


