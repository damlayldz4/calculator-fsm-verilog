module calculator (
    input wire clk,
    input wire reset,
    input wire start,
    input wire enter,
    input wire [3:0] data_in,
    input wire [1:0] compute_op,

    output wire [6:0] hex3,          // FSM letter display (A, b, C, d)
    output wire [6:0] hex2, hex1, hex0, // BCD result
    output wire done,
    output wire div_by_zero,
    output wire negative
);

    // FSM outputs
    wire [2:0] op_code;
    wire data_sel;        // 1-bit write address: 0 -> reg0 (A), 1 -> reg1 (B)
    wire wr_en;
    wire [2:0] fsm_state;
    wire [6:0] letters;

    // ALU output internal (signed result, internal use only)
    wire signed [7:0] internal_result;

    // === FSM Instance ===
    fsm controller (
        .clk(clk),
        .reset(reset),
        .start(start),
        .enter(enter),
        .op_code(op_code),
        .data_sel(data_sel),
        .wr_en(wr_en),
        .letters(letters),
        .state_out(fsm_state)
    );

    // === Datapath Instance ===
    calculator_datapath datapath (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .write_addr(data_sel),
        .op_code(op_code),
        .compute_op(compute_op),
        .wr_en(wr_en),
        .result(internal_result),   // Internal only
        .done(done),
        .div_by_zero(div_by_zero),
        .negative(negative)
    );

    // === Display FSM state letter on HEX3 ===
    assign hex3 = letters;

    // === Display numerical result converted to BCD ===
    display_logic display (
        .binary_in(internal_result),
        .seg_hundreds(hex2),
        .seg_tens(hex1),
        .seg_ones(hex0)
    );

endmodule