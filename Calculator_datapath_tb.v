`timescale 1ns / 1ps

module calculator_datapath_tb;

    // Inputs
    reg clk;
    reg reset;
    reg [3:0] data_in;
    reg write_addr;
    reg [2:0] op_code;
    reg [1:0] compute_op;
    reg wr_en;

    // Outputs
    wire [7:0] result;
    wire done;
    wire div_by_zero;
    wire negative;

    // Connect to the calculator datapath
    calculator_datapath uut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .write_addr(write_addr),
        .op_code(op_code),
        .compute_op(compute_op),
        .wr_en(wr_en),
        .result(result),
        .done(done),
        .div_by_zero(div_by_zero),
        .negative(negative)
    );

    // Generate clock signal (period = 10ns)
    initial clk = 0;
    always #5 clk = ~clk;

    // Main test scenario
    initial begin
        $display("==== CALCULATOR_DATAPATH TEST START ====");

        reset = 1;
        wr_en = 0;
        data_in = 0;
        write_addr = 0;
        op_code = 3'b000;
        compute_op = 2'b00;

        #20;
        reset = 0;

        // Write 5 to Register A (reg0)
        data_in = 4'd5;
        write_addr = 0;      // Select reg0
        wr_en = 1;
        #10;
        wr_en = 0;

        // Write 2 to Register B (reg1)
        data_in = 4'd2;
        write_addr = 1;      // Select reg1
        wr_en = 1;
        #10;
        wr_en = 0;

        // Perform subtraction: A - B
        op_code = 3'b001;        // Compute mode
        compute_op = 2'b01;      // Subtract
        #20;                     // Wait for ALU to process

        // Show the result
        $display("A = 5, B = 2, Operation = SUB");
        $display("Result      = %d", result);
        $display("Done        = %b", done);
        $display("Negative    = %b", negative);
        $display("Div by zero = %b", div_by_zero);

        $display("==== CALCULATOR_DATAPATH TEST END ====");
        $stop;
    end

endmodule