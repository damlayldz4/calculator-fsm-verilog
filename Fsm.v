// === fsm ===
// Finite State Machine to control calculator operation flow

module fsm (
    input wire clk, reset, start, enter,      // Main control inputs

    output reg [2:0] op_code,                 // Operation code for datapath
    output reg data_sel,                      // Register selector: 0 = A, 1 = B
    output reg wr_en,                         // Write enable for register
    output reg [6:0] letters,                 // HEX3 display output
    output reg [2:0] state_out               // Current state (for debugging / waveform view)
);

    // Define state codes
    localparam IDLE   = 3'b000,
               START  = 3'b001,
               GET_A  = 3'b010,
               DISP_A = 3'b011,
               GET_B  = 3'b100,
               DISP_B = 3'b101,
               COMPUTE= 3'b110,
               RESULT = 3'b111;

    // Segment patterns for letters to be displayed on HEX3
    localparam LETTER_A = 7'b0001000,
               LETTER_b = 7'b0000011,
               LETTER_C = 7'b1000110,
               LETTER_d = 7'b0100001,
               BLANK    = 7'b1111111;

    reg [2:0] state, next_state;

    // State update on rising edge of clock or reset
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            state <= IDLE;          // If reset is active, go to IDLE
        else
            state <= next_state;    // Otherwise, move to the next state
    end

    // Next state logic based on current state and inputs
    always @(*)
    begin
        case (state)

            IDLE:
                next_state = (start) ? START : IDLE;

            START:
                next_state = GET_A;

            GET_A:
                next_state = (enter) ? DISP_A : GET_A;

            DISP_A:
                next_state = (!enter) ? GET_B : DISP_A;

            GET_B:
                next_state = (enter) ? DISP_B : GET_B;

            DISP_B:
                next_state = (!enter) ? COMPUTE : DISP_B;

            COMPUTE:
                next_state = (enter) ? RESULT : COMPUTE;

            RESULT:
                next_state = (!enter) ? IDLE : RESULT;

            default:
                next_state = IDLE;

        endcase
    end

    // Outputs based on the current state
    always @(*)
    begin
        // Default values (safe state)
        op_code  = 3'b000;
        data_sel = 0;
        wr_en    = 0;
        letters  = BLANK;
        state_out = state;   // So we can see state changes in waveform

        // Update outputs depending on the state
        case (state)

            GET_A:
            begin
                letters  = LETTER_A;     // Show "A"
                op_code  = 3'b010;       // Tell datapath to prepare for input A
                data_sel = 1'b0;         // Select register A
                wr_en    = 1;            // Enable write
            end

            DISP_A:
                letters = LETTER_A;      // Keep showing "A" while waiting

            GET_B:
            begin
                letters  = LETTER_b;     // Show "b"
                op_code  = 3'b100;       // Tell datapath to prepare for input B
                data_sel = 1'b1;         // Select register B
                wr_en    = 1;
            end

            DISP_B:
                letters = LETTER_b;      // Keep showing "b"

            COMPUTE:
            begin
                letters = LETTER_C;      // Show "C" to indicate computation
                op_code = 3'b001;        // Compute operation
                wr_en   = 0;             // Don't write during compute
            end

            RESULT:
            begin
                letters = LETTER_d;      // Show "d" to indicate result stage
                op_code = 3'b001;        // Maintain compute mode
            end

        endcase
    end

endmodule