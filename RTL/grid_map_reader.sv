
module grid_map_reader (
    input  logic [255:0] obstacle_map,

    input  logic [3:0] x,
    input  logic [3:0] y,

    output logic       is_obstacle
);

    logic [7:0] cell_index;


    assign cell_index = {y, x};

    assign is_obstacle = obstacle_map[cell_index];

endmodule
