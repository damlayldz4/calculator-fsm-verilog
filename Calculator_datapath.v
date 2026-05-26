module calculator_datapath(

    input wire clk,                     // Clock signal
    input wire reset,                   // Reset signal (active HIGH)
    input wire [3:0] data_in,           // 4-bit input data
    input wire write_addr,              // Selects which register to write to (0 or 1)
    input wire [2:0] op_code,           // Main-operation code
    input wire [1:0] compute_op,        // Sub-operation code (ADD, SUB, MUL, DIV)
    input wire wr_en,                   // Write enable

    output wire signed [7:0] result,    // ? correct type!
    output wire done,                   // Computation done signal
    output wire div_by_zero,            // Division by zero error signal
    output wire negative                // Negative result signal (for subtraction)

);

    // Internal connections
    wire [1:0] sel;                     // Decoder output: select register A or B
    wire [3:0] reg0_out, reg1_out;      // Outputs of the registers
    wire [3:0] mux_out0, mux_out1;      // Inputs to the registers


    // Decoder for selecting which register to write
    decoder_1to2 decoder_inst (
        .write_addr(write_addr),
        .sel(sel)
    );


    // Muxes for selecting between old and new data
    mux2to1_4bit mux0 (
        .sel(sel[0]),
        .in0(reg0_out),
        .in1(data_in),
        .out(mux_out0)
    );

    mux2to1_4bit mux1 (
        .sel(sel[1]),
        .in0(reg1_out),
        .in1(data_in),
        .out(mux_out1)
    );


    // Register A
    dff4_en reg0 (
        .clk(clk),
        .reset(reset),          // Active-high reset
        .en(wr_en & sel[0]),
        .data_in(mux_out0),
        .data_out(reg0_out)
    );


    // Register B
    dff4_en reg1 (
        .clk(clk),
        .reset(reset),          // Active-high reset
        .en(wr_en & sel[1]),
        .data_in(mux_out1),
        .data_out(reg1_out)
    );


    // ALU
    alu alu_inst (
        .clk(clk),
        .reset(reset),          // Active-high reset
        .A(reg0_out),
        .B(reg1_out),
        .op_code(op_code),
        .compute_op(compute_op),
        .result(result),
        .done(done),
        .div_by_zero(div_by_zero),
        .negative(negative)
    );

endmodule