
module cost_calculator (

    input logic [3:0] current_x,
    input logic [3:0] current_y,

    input logic [3:0] goal_x,
    input logic [3:0] goal_y,

    input logic [7:0] g_cost,

    output logic [7:0] h_cost,
    output logic [8:0] f_cost

);

    logic [3:0] dx;
    logic [3:0] dy;

    always_comb begin

        // Calculate absolute X distance
        if (goal_x >= current_x)
            dx = goal_x - current_x;
        else
            dx = current_x - goal_x;

        // Calculate absolute Y distance
        if (goal_y >= current_y)
            dy = goal_y - current_y;
        else
            dy = current_y - goal_y;

        // Manhattan distance
        h_cost = {4'b0000, dx} + {4'b0000, dy};

        // Total estimated cost
        f_cost = {1'b0, g_cost} + {1'b0, h_cost};

    end

endmodule
