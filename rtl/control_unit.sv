module control_unit (
    input  logic        clk,
    input  logic        rst,        

    input  logic        in_valid,
    output logic        in_ready,

    input  logic [1:0]  opcode,

    input  logic        out_ready,
    output logic        out_valid,

    output logic        dp_enable
);

    logic busy;
    logic stage_valid;

    // Ready logic
    assign in_ready = !busy && (out_ready || !stage_valid);

    always_ff @(posedge clk) begin
        if (rst) begin
            busy        <= 1'b0;
            stage_valid <= 1'b0;
            out_valid   <= 1'b0;
        end else begin
            // Track validity
            if (in_ready)
                stage_valid <= in_valid;

            // Busy only for VMUL
            if (in_ready && opcode == 2'b01)
                busy <= 1'b1;
            else
                busy <= 1'b0;

            // Output valid
            if (out_ready)
                out_valid <= stage_valid;
        end
    end

    // Datapath enable:
    // - must be ready
    // - must NOT be NOP
    assign dp_enable = in_ready && (opcode != 2'b11);

endmodule
