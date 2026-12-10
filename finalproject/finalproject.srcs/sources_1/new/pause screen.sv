// Pause screen text: "PAUSED"
//
// from matthewjcho/doodle_jump pause_screen.vhd
//   https://github.com/matthewjcho/doodle_jump/blob/main/pause_screen.vhd
//   lines 18-19:  placement_x = 400, placement_y = 300 (center point)
//   lines 33-117: letters P, A, U, S, E, D as rectangles around the center,
//                 each letter 80 pixels tall with 5 pixel wide strokes
//   lines 24-26:  letters drawn in blue on black, now set in arrows.sv
//   Ported to SystemVerilog. The pause_state check moved to arrows.sv,
//   which shows the text only in STATE_PAUSED.

module pause_screen (
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,
    output logic        letters_on     // pixel is part of "PAUSED"
);

    localparam logic [10:0] placement_x = 11'd400;
    localparam logic [10:0] placement_y = 11'd300;

    logic letter_P, letter_A, letter_U, letter_S, letter_E, letter_D;

    always_comb begin : display_pause

        // P
        letter_P =
            (pixel_col >= placement_x - 150 && pixel_col <= placement_x - 145 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x - 150 && pixel_col <= placement_x - 120 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y - 35) ||
            (pixel_col >= placement_x - 150 && pixel_col <= placement_x - 120 &&
             pixel_row >= placement_y       && pixel_row <= placement_y + 5) ||
            (pixel_col >= placement_x - 125 && pixel_col <= placement_x - 120 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y);

        // A
        letter_A =
            (pixel_col >= placement_x - 100 && pixel_col <= placement_x - 95 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x - 75  && pixel_col <= placement_x - 70 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x - 100 && pixel_col <= placement_x - 70 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y - 35) ||
            (pixel_col >= placement_x - 100 && pixel_col <= placement_x - 70 &&
             pixel_row >= placement_y       && pixel_row <= placement_y + 5);

        // U
        letter_U =
            (pixel_col >= placement_x - 50 && pixel_col <= placement_x - 45 &&
             pixel_row >= placement_y - 40 && pixel_row <= placement_y + 35) ||
            (pixel_col >= placement_x - 25 && pixel_col <= placement_x - 20 &&
             pixel_row >= placement_y - 40 && pixel_row <= placement_y + 35) ||
            (pixel_col >= placement_x - 50 && pixel_col <= placement_x - 20 &&
             pixel_row >= placement_y + 35 && pixel_row <= placement_y + 40);

        // S
        letter_S =
            (pixel_col >= placement_x      && pixel_col <= placement_x + 30 &&
             pixel_row >= placement_y - 40 && pixel_row <= placement_y - 35) ||
            (pixel_col >= placement_x      && pixel_col <= placement_x + 5 &&
             pixel_row >= placement_y - 40 && pixel_row <= placement_y) ||
            (pixel_col >= placement_x      && pixel_col <= placement_x + 30 &&
             pixel_row >= placement_y      && pixel_row <= placement_y + 5) ||
            (pixel_col >= placement_x + 25 && pixel_col <= placement_x + 30 &&
             pixel_row >= placement_y      && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x      && pixel_col <= placement_x + 30 &&
             pixel_row >= placement_y + 35 && pixel_row <= placement_y + 40);

        // E
        letter_E =
            (pixel_col >= placement_x + 50 && pixel_col <= placement_x + 55 &&
             pixel_row >= placement_y - 40 && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x + 50 && pixel_col <= placement_x + 80 &&
             pixel_row >= placement_y - 40 && pixel_row <= placement_y - 35) ||
            (pixel_col >= placement_x + 50 && pixel_col <= placement_x + 80 &&
             pixel_row >= placement_y      && pixel_row <= placement_y + 5) ||
            (pixel_col >= placement_x + 50 && pixel_col <= placement_x + 80 &&
             pixel_row >= placement_y + 35 && pixel_row <= placement_y + 40);

        // D
        letter_D =
            (pixel_col >= placement_x + 100 && pixel_col <= placement_x + 105 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x + 100 && pixel_col <= placement_x + 125 &&
             pixel_row >= placement_y - 40  && pixel_row <= placement_y - 35) ||
            (pixel_col >= placement_x + 100 && pixel_col <= placement_x + 125 &&
             pixel_row >= placement_y + 35  && pixel_row <= placement_y + 40) ||
            (pixel_col >= placement_x + 125 && pixel_col <= placement_x + 130 &&
             pixel_row >= placement_y - 35  && pixel_row <= placement_y + 35);

        letters_on = letter_P || letter_A || letter_U || letter_S || letter_E || letter_D;
    end

endmodule

