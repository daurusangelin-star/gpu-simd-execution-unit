module datapath #(
    parameter int LANES = 4,
    parameter int WIDTH = 8
)(
    input  logic                     clk,
    input  logic                     rst,
    input  logic                     enable,
    input  logic [1:0]               opcode,
    input  logic [LANES-1:0]         lane_mask,   // NEW

    input  logic [LANES*WIDTH-1:0]   a_vec,
    input  logic [LANES*WIDTH-1:0]   b_vec,

    output logic [LANES*WIDTH-1:0]   result_vec
);

    genvar i;
    generate
        for (i = 0; i < LANES; i++) begin : SIMD_OP
            always_ff @(posedge clk) begin
                if (rst) begin
                    result_vec[i*WIDTH +: WIDTH] <= '0;
                end
                else if (enable && lane_mask[i]) begin
                    case (opcode)
                        2'b00: result_vec[i*WIDTH +: WIDTH]
                               <= a_vec[i*WIDTH +: WIDTH]
                                + b_vec[i*WIDTH +: WIDTH];

                        2'b01: result_vec[i*WIDTH +: WIDTH]
                               <= a_vec[i*WIDTH +: WIDTH]
                                * b_vec[i*WIDTH +: WIDTH];

                        2'b10: result_vec[i*WIDTH +: WIDTH]
                               <= a_vec[i*WIDTH +: WIDTH]
                                & b_vec[i*WIDTH +: WIDTH];

                        default: ; // NOP
                    endcase
                end
                // else: masked lanes HOLD their value
            end
        end
    endgenerate

endmodule
