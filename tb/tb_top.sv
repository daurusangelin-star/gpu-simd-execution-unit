module tb_top;

    // ------------------------------------------------------------
    // Parameters
    // ------------------------------------------------------------
    localparam int LANES = 4;
    localparam int WIDTH = 8;

    // ------------------------------------------------------------
    // Signals
    // ------------------------------------------------------------
    logic clk;
    logic rst;

    logic in_valid;
    logic in_ready;
    logic out_valid;
    logic out_ready;

    logic [1:0] opcode;
    logic [LANES-1:0] lane_mask;

    logic [LANES*WIDTH-1:0] a_vec;
    logic [LANES*WIDTH-1:0] b_vec;
    logic [LANES*WIDTH-1:0] result_vec;

    // For assertions
    logic [LANES*WIDTH-1:0] prev_result_vec;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    top #(
        .LANES(LANES),
        .WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .opcode(opcode),
        .lane_mask(lane_mask),
        .a_vec(a_vec),
        .b_vec(b_vec),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .result_vec(result_vec)
    );

    // ------------------------------------------------------------
    // Clock generation
    // ------------------------------------------------------------
    always #5 clk = ~clk;

    // ------------------------------------------------------------
    // Track previous output (for assertions)
    // ------------------------------------------------------------
    always @(posedge clk) begin
        prev_result_vec <= result_vec;
    end

    // ------------------------------------------------------------
    // ASSERTION:
    // Output must not change when downstream is stalled
    // ------------------------------------------------------------
    always @(posedge clk) begin
        if (!out_ready && out_valid) begin
            if (result_vec !== prev_result_vec) begin
                $error("ERROR: result_vec changed while out_ready = 0");
            end
        end
    end

    // ------------------------------------------------------------
    // Task: send one instruction (SAFE – no deadlock)
    // ------------------------------------------------------------
    task send_op;
        input [1:0] op;
        input [LANES-1:0] mask;
        input [LANES*WIDTH-1:0] a;
        input [LANES*WIDTH-1:0] b;
        begin
            // Wait until DUT is ready
            @(posedge clk);
            while (!in_ready)
                @(posedge clk);

            opcode    <= op;
            lane_mask <= mask;
            a_vec     <= a;
            b_vec     <= b;
            in_valid  <= 1'b1;

            @(posedge clk);
            in_valid <= 1'b0;
        end
    endtask

    // ------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------
    initial begin
        $dumpfile("sim/wave.vcd");
        $dumpvars(0, tb_top);

        // Init
        clk       = 0;
        rst       = 1;
        in_valid  = 0;
        out_ready = 1;
        opcode    = 0;
        lane_mask = '1;
        a_vec     = 0;
        b_vec     = 0;

        // Apply reset
        #20;
        rst = 0;

        // ---------------- TEST 1: VADD ----------------
        send_op(
            2'b00,
            4'b1111,
            {8'd4, 8'd3, 8'd2, 8'd1},
            {8'd40,8'd30,8'd20,8'd10}
        );

        // ---------------- TEST 2: VMUL (multi-cycle) ----------------
        send_op(
            2'b01,
            4'b1111,
            {8'd2,8'd2,8'd2,8'd2},
            {8'd3,8'd4,8'd5,8'd6}
        );

        // ---------------- TEST 3: Lane masking ----------------
        // Mask lane 2 OFF
        send_op(
            2'b00,
            4'b1011,
            {8'd1,8'd1,8'd1,8'd1},
            {8'd5,8'd5,8'd5,8'd5}
        );

        // ---------------- TEST 4: Backpressure ----------------
        out_ready = 0;
        send_op(
            2'b00,
            4'b1111,
            {8'd9,8'd9,8'd9,8'd9},
            {8'd1,8'd1,8'd1,8'd1}
        );
        #30;
        out_ready = 1;

        // ---------------- TEST 5: NOP ----------------
        send_op(
            2'b11,
            4'b1111,
            32'hDEADBEEF,
            32'hCAFEBABE
        );

        // Drain pipeline
        out_ready = 1;
        @(posedge clk);
        @(posedge clk);
        
        // ---------------- TEST: Lane masking (NO stall) ----------------
        out_ready = 1;

        send_op(
            2'b00,          // VADD
            4'b1011,        // lane 2 masked OFF
            {8'd10,8'd20,8'd30,8'd40},
            {8'd1, 8'd1, 8'd1, 8'd1}
        );

        #100;
        $finish;
    end

endmodule
