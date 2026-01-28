module top #(
    parameter int LANES = 4,
    parameter int WIDTH = 8
)(
    input  logic                     clk,
    input  logic                     rst,

    input  logic                     in_valid,
    output logic                     in_ready,
    input  logic [1:0]               opcode,

    input  logic [LANES-1:0]         lane_mask,   // NEW

    input  logic [LANES*WIDTH-1:0]   a_vec,
    input  logic [LANES*WIDTH-1:0]   b_vec,

    output logic                     out_valid,
    input  logic                     out_ready,
    output logic [LANES*WIDTH-1:0]   result_vec
);

    logic dp_enable;

    control_unit ctrl (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .opcode(opcode),
        .out_ready(out_ready),
        .out_valid(out_valid),
        .dp_enable(dp_enable)
    );

    datapath #(
        .LANES(LANES),
        .WIDTH(WIDTH)
    ) dp (
        .clk(clk),
        .rst(rst),
        .enable(dp_enable),
        .opcode(opcode),
        .lane_mask(lane_mask),   // MUST MATCH NAME
        .a_vec(a_vec),
        .b_vec(b_vec),
        .result_vec(result_vec)
    );

endmodule
