module fsm_tb;

    // Inputs to the FSM
    reg clk;
    reg reset;
    reg start;
    reg enter;

    // Outputs from the FSM
    wire [2:0] op_code;     // Control signal for datapath
    wire data_sel;          // Register selector (A or B)
    wire wr_en;             // Write enable
    wire [6:0] letters;     // Output to HEX3
    wire [2:0] state_out;   // Current FSM state (for observation)

    // Instantiate the FSM module under test (UUT)
    fsm uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .enter(enter),
        .op_code(op_code),
        .data_sel(data_sel),
        .wr_en(wr_en),
        .letters(letters),
        .state_out(state_out)
    );

    // Clock generation: toggles every 5 time units
    initial clk = 0;
    always #5 clk = ~clk;

    // Helper task: Simulates a short 'enter' button press
    task press_enter;
    begin
        @(posedge clk); enter = 1;   // Press on clock edge
        @(posedge clk); enter = 0;   // Release on next edge
    end
    endtask

    // Main stimulus block
    initial begin

        $display("\n=== FSM TEST START ===");

        // Step 1: Apply reset
        reset = 1;
        start = 0;
        enter = 0;

        #20;
        reset = 0;

        // Step 2: Start FSM operation (IDLE -> START -> GET_A)
        @(posedge clk);
        start = 1;

        @(posedge clk);
        start = 0;

        // Step 3: Simulate user entering A value (GET_A -> DISP_A)
        #30;
        press_enter();

        // Step 4: Simulate entering B value (GET_B -> DISP_B)
        #30;
        press_enter();

        // Step 5: Trigger computation (COMPUTE -> RESULT)
        #30;
        press_enter();

        // === Sampling: Check values during RESULT state ===
        @(posedge clk);

        $display("State      = %b", state_out);   // Should be RESULT
        $display("OP_CODE    = %b", op_code);     // Should be compute mode
        $display("WR_EN      = %b", wr_en);       // Should be 0 (no write)
        $display("DATA_SEL   = %b", data_sel);    // Not important in RESULT
        $display("LETTERS    = %b", letters);     // Should show 'd' pattern

        $display("=== FSM TEST END ===");

        $stop;   // End simulation
    end

endmodule