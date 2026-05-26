// === display_logic ===
// Converts an 8-bit binary input to three 7-segment display outputs (hundreds, tens, ones)

module display_logic (
    input wire [7:0] binary_in,                         // Input value to be displayed (0-255 expected)
    output reg [6:0] seg_hundreds, seg_tens, seg_ones   // Outputs for 7-segment displays (active-low)
);

    reg [3:0] hundreds, tens, ones;

    always @(*) begin
        // Break the binary number into decimal digits
        hundreds = binary_in / 100;          // Get the hundreds digit
        tens     = (binary_in % 100) / 10;   // Then the tens digit
        ones     = binary_in % 10;           // And the ones digit

        // Convert hundreds digit to 7-segment code
        case (hundreds)
            0: seg_hundreds = 7'b1000000;    // Display 0
            1: seg_hundreds = 7'b1111001;    // Display 1
            2: seg_hundreds = 7'b0100100;    // Display 2
            3: seg_hundreds = 7'b0110000;    // Display 3
            4: seg_hundreds = 7'b0011001;    // Display 4
            5: seg_hundreds = 7'b0010010;    // Display 5
            6: seg_hundreds = 7'b0000010;    // Display 6
            7: seg_hundreds = 7'b1111000;    // Display 7
            8: seg_hundreds = 7'b0000000;    // Display 8
            9: seg_hundreds = 7'b0010000;    // Display 9
            default: seg_hundreds = 7'b1111111; // Blank if out of range
        endcase

        // Convert tens digit to 7-segment code
        case (tens)
            0: seg_tens = 7'b1000000;
            1: seg_tens = 7'b1111001;
            2: seg_tens = 7'b0100100;
            3: seg_tens = 7'b0110000;
            4: seg_tens = 7'b0011001;
            5: seg_tens = 7'b0010010;
            6: seg_tens = 7'b0000010;
            7: seg_tens = 7'b1111000;
            8: seg_tens = 7'b0000000;
            9: seg_tens = 7'b0010000;
            default: seg_tens = 7'b1111111; // Blank if invalid
        endcase

        // Convert ones digit to 7-segment code
        case (ones)
            0: seg_ones = 7'b1000000;
            1: seg_ones = 7'b1111001;
            2: seg_ones = 7'b0100100;
            3: seg_ones = 7'b0110000;
            4: seg_ones = 7'b0011001;
            5: seg_ones = 7'b0010010;
            6: seg_ones = 7'b0000010;
            7: seg_ones = 7'b1111000;
            8: seg_ones = 7'b0000000;
            9: seg_ones = 7'b0010000;
            default: seg_ones = 7'b1111111; // Blank if invalid
        endcase
    end

endmodule