// Start screen text: "PRESS BTNC TO START"
// Change MSG and MSG_LEN to change the text. Supported: A-Z, 0-9, space, !
//
// from matthewjcho/doodle_jump pause_screen.vhd
//   https://github.com/matthewjcho/doodle_jump/blob/main/pause_screen.vhd
//   Text screen module: takes pixel_row and pixel_col, tests each pixel
//   against letter regions, and outputs an "on" signal the top level uses
//   to color the pixel. Here the state check (pause_state there) moved to
//   arrows.sv, which shows the text only in STATE_IDLE.
//
// from matthewjcho/doodle_jump welcome_screen.vhd lines 125-489
//   "PRESS BTN0 TO START JUMPING": 5x7 letters built from 4x4 pixel blocks
//   with a 1 block gap between letters. Same letter size and spacing here,
//   but read from a font table and a message string instead of one
//   pixel range test per block.

module start_text #(
    parameter int TEXT_X = 174,      // left edge of the first letter
    parameter int TEXT_Y = 571,      // top edge of the letters (down arrow ends at row 569)
    parameter int BLOCK  = 4,        // size of one font pixel on screen
    parameter int PAD_X  = 8,        // black border left and right of the text
    parameter int PAD_Y  = 1         // black border above and below the text
)(
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,
    output logic        text_on,     // pixel is part of a letter
    output logic        banner_on    // pixel is inside the black box behind the text
);

    localparam int MSG_LEN = 19;
    localparam logic [8*MSG_LEN-1:0] MSG = "PRESS BTNC TO START";

    localparam int CELL_W = 6 * BLOCK;                 // 5 pixel letter + 1 pixel gap
    localparam int TEXT_W = MSG_LEN * CELL_W - BLOCK;  // no gap after last letter
    localparam int TEXT_H = 7 * BLOCK;

    // 5x7 font: returns one row of a glyph, bit 4 = leftmost pixel
    function automatic logic [4:0] glyph_row(input logic [7:0] ch, input logic [2:0] r);
        logic [34:0] g;
        case (ch)
            " "  : g = 35'b00000_00000_00000_00000_00000_00000_00000;
            "A"  : g = 35'b01110_10001_10001_11111_10001_10001_10001;
            "B"  : g = 35'b11110_10001_10001_11110_10001_10001_11110;
            "C"  : g = 35'b01111_10000_10000_10000_10000_10000_01111;
            "D"  : g = 35'b11110_10001_10001_10001_10001_10001_11110;
            "E"  : g = 35'b11111_10000_10000_11110_10000_10000_11111;
            "F"  : g = 35'b11111_10000_10000_11110_10000_10000_10000;
            "G"  : g = 35'b01111_10000_10000_10011_10001_10001_01110;
            "H"  : g = 35'b10001_10001_10001_11111_10001_10001_10001;
            "I"  : g = 35'b11111_00100_00100_00100_00100_00100_11111;
            "J"  : g = 35'b11111_00010_00010_00010_00010_10010_01100;
            "K"  : g = 35'b10001_10010_10100_11000_10100_10010_10001;
            "L"  : g = 35'b10000_10000_10000_10000_10000_10000_11111;
            "M"  : g = 35'b10001_11011_10101_10101_10001_10001_10001;
            "N"  : g = 35'b10001_11001_10101_10011_10001_10001_10001;
            "O"  : g = 35'b01110_10001_10001_10001_10001_10001_01110;
            "P"  : g = 35'b11110_10001_10001_11110_10000_10000_10000;
            "Q"  : g = 35'b01110_10001_10001_10001_10101_10010_01101;
            "R"  : g = 35'b11110_10001_10001_11110_10100_10010_10001;
            "S"  : g = 35'b01111_10000_10000_01110_00001_00001_11110;
            "T"  : g = 35'b11111_00100_00100_00100_00100_00100_00100;
            "U"  : g = 35'b10001_10001_10001_10001_10001_10001_01110;
            "V"  : g = 35'b10001_10001_10001_10001_10001_01010_00100;
            "W"  : g = 35'b10001_10001_10001_10101_10101_11011_10001;
            "X"  : g = 35'b10001_10001_01010_00100_01010_10001_10001;
            "Y"  : g = 35'b10001_10001_01010_00100_00100_00100_00100;
            "Z"  : g = 35'b11111_00001_00010_00100_01000_10000_11111;
            "0"  : g = 35'b01110_10001_10011_10101_11001_10001_01110;
            "1"  : g = 35'b00100_01100_00100_00100_00100_00100_01110;
            "2"  : g = 35'b01110_10001_00001_00010_00100_01000_11111;
            "3"  : g = 35'b11110_00001_00001_01110_00001_00001_11110;
            "4"  : g = 35'b10001_10001_10001_11111_00001_00001_00001;
            "5"  : g = 35'b11111_10000_10000_11110_00001_00001_11110;
            "6"  : g = 35'b01110_10000_10000_11110_10001_10001_01110;
            "7"  : g = 35'b11111_00001_00010_00100_00100_00100_00100;
            "8"  : g = 35'b01110_10001_10001_01110_10001_10001_01110;
            "9"  : g = 35'b01110_10001_10001_01111_00001_00001_01110;
            "!"  : g = 35'b00100_00100_00100_00100_00100_00000_00100;
            default: g = '0;
        endcase
        glyph_row = g[(6-r)*5 +: 5];
    endfunction


    logic [10:0] dx, dy;
    logic [5:0]  char_idx;
    logic [2:0]  font_col, font_row;
    logic [7:0]  ch;
    logic [4:0]  bits;

    always_comb begin
        text_on   = 1'b0;
        banner_on = 1'b0;
        dx        = pixel_col - TEXT_X;
        dy        = pixel_row - TEXT_Y;
        char_idx  = '0;
        font_col  = '0;
        font_row  = '0;
        ch        = 8'h20;
        bits      = '0;

        // black box behind the text
        if (pixel_col >= TEXT_X - PAD_X && pixel_col < TEXT_X + TEXT_W + PAD_X &&
            pixel_row >= TEXT_Y - PAD_Y && pixel_row < TEXT_Y + TEXT_H + PAD_Y) begin
            banner_on = 1'b1;
        end

        // letters
        if (pixel_col >= TEXT_X && pixel_col < TEXT_X + TEXT_W &&
            pixel_row >= TEXT_Y && pixel_row < TEXT_Y + TEXT_H) begin

            char_idx = dx / CELL_W;
            font_col = (dx % CELL_W) / BLOCK;   // 0-4 letter, 5 gap
            font_row = dy / BLOCK;               // 0-6

            ch   = MSG[(MSG_LEN-1-char_idx)*8 +: 8];
            bits = glyph_row(ch, font_row);

            if (font_col < 5 && bits[4-font_col])
                text_on = 1'b1;
        end
    end

endmodule