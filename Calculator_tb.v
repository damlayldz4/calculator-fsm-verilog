module calculator_tb;

    // Inputs
    reg clk;
    reg reset;
    reg start;
    reg enter;
    reg [3:0] data_in;
    reg [1:0] compute_op;

    // Outputs
    wire [6:0] hex3, hex2, hex1, hex0;
    wire done;
    wire div_by_zero;
    wire negative;

    // Internal observation
    wire signed [7:0] result;
    assign result = uut.internal_result; // if internal_result is declared as public

    // Instantiate calculator
    calculator uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .enter(enter),
        .data_in(data_in),
        .compute_op(compute_op),
        .hex3(hex3),
        .hex2(hex2),
        .hex1(hex1),
        .hex0(hex0),
        .done(done),
        .div_by_zero(div_by_zero),
        .negative(negative)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // ENTER task
    task press_enter;
    begin
        @(posedge clk); enter = 1;
        @(posedge clk); enter = 0;
    end
    endtask

    initial begin
        $display("=== CALCULATOR SYSTEM SIMPLE TEST START ===");

        // Initial conditions
        reset = 1; start = 0; enter = 0;
        data_in = 0; compute_op = 2'b10; // multiplication
        #20;
        reset = 0;

        // Start FSM
        @(posedge clk); start = 1;
        @(posedge clk); start = 0;

        // Input A = 6
        data_in = 4'd6;
        press_enter();

        // Input B = 3
        data_in = 4'd3;
        press_enter();

        // Compute
        press_enter();

        // Wait for done signal
        wait(done == 1);
        @(posedge clk);

        $display("A = 6 | B = 3 | Op = 10 (MUL)");
        $display("RESULT (signed) = %d", result);
        $display("NEGATIVE = %b | DIV_BY_ZERO = %b | DONE = %b", negative, div_by_zero, done);
        $display("HEX3 = %b | HEX2 = %b | HEX1 = %b | HEX0 = %b", hex3, hex2, hex1, hex0);

        $display("=== CALCULATOR SYSTEM SIMPLE TEST END ===");

        $stop;
    end

endmodule