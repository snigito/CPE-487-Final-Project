//------------------------------------------------------------------
// arrow_shape
// Answers one question for every pixel: is this pixel part of the arrow?
//   on = 1 -> color this pixel
//   on = 0 -> leave this pixel alone
//
// The arrow is built from rows, counted from the tip:
//   head  = each row is 2 pixels wider than the last (a triangle)
//   shaft = every row is the same width (a rectangle)
//
// Numbers in the comments below use SIZE = 40.
//------------------------------------------------------------------
module arrow_shape #(
    parameter int SIZE   = 40,    // half the arrow size, so the whole arrow fits in an 81 x 81 box
    parameter int DIR    = 2,     // which way the arrow points: 0 left, 1 down, 2 up, 3 right
    parameter bit HOLLOW = 1'b0,  // 1 = outline only (targets), 0 = solid (moving arrows)
    parameter int THICK  = 4      // outline thickness in pixels
) (
    input  logic [10:0]        pixel_row,  // row of the pixel being drawn right now
    input  logic [10:0]        pixel_col,  // column of the pixel being drawn right now
    input  logic signed [11:0] x,          // column of the arrow's center
    input  logic signed [11:0] y,          // row of the arrow's center (signed, so the arrow can go above the screen)
    output logic               on          // 1 = this pixel is part of the arrow
);

    // slanted edges look thinner, so the head's hole uses a bigger step (6 instead of 4)
    localparam int TIP = THICK + THICK / 2;

    logic signed [12:0] lx, ly;   // pixel position inside the box: 0 = left/top edge, 80 = right/bottom edge
    logic signed [12:0] u;        // how many rows from the tip
    logic signed [12:0] v;        // how far from the middle line (negative on one side)
    logic signed [12:0] av;       // how far from the middle line (always positive)
    logic               in_box;   // 1 = pixel is inside the 81 x 81 box
    logic               outer;    // 1 = pixel is inside the full arrow
    logic               inner;    // 1 = pixel is inside a smaller copy of the arrow (the hole)

    always_comb begin : ArrowShape

        // Step 1: measure the pixel from the top-left corner of the box
        lx = $signed({2'b00, pixel_col}) - x + SIZE;   // column inside the box (0 to 80 when inside)
        ly = $signed({2'b00, pixel_row}) - y + SIZE;   // row inside the box (0 to 80 when inside)

        // Step 2: choose where the tip is, so u counts rows from the tip
        //         and v measures sideways from the middle line
        case (DIR)
            0:       begin u = lx;            v = ly - SIZE; end  // left:  tip on the left edge, count from the left
            1:       begin u = 2 * SIZE - ly; v = lx - SIZE; end  // down:  tip on the bottom edge, count from the bottom
            2:       begin u = ly;            v = lx - SIZE; end  // up:    tip on the top edge, count from the top
            default: begin u = 2 * SIZE - lx; v = ly - SIZE; end  // right: tip on the right edge, count from the right
        endcase

        // drop the minus sign: left of the middle and right of the middle count the same
        av = (v < 0) ? -v : v;

        // Step 3: is the pixel inside the 81 x 81 box at all?
        in_box = (lx >= 0) && (lx <= 2 * SIZE) &&      // between the left and right edges
                 (ly >= 0) && (ly <= 2 * SIZE);        // between the top and bottom edges

        // Step 4: is the pixel inside the solid arrow?
        outer = in_box &&
                (((u <= SIZE) && (av <= u)) ||         // head: rows 0-40, row u reaches u pixels out from the middle
                 ((u >= SIZE) && (av <= SIZE / 2)));   // shaft: rows 40-80, every row reaches 20 pixels out

        // Step 5: a smaller arrow inside the first one, 4 pixels in on every side (the hole)
        inner = ((u <= SIZE - THICK) && (av <= u - TIP)) ||          // smaller head: stops 4 rows early, 6 pixels in
                ((u >= SIZE - THICK) && (u <= 2 * SIZE - THICK) &&   // smaller shaft: stops 4 rows before the back
                 (av <= SIZE / 2 - THICK));                          //                and is 4 pixels narrower each side

        // Step 6: solid arrow = the full arrow, hollow arrow = the full arrow minus the hole
        on = HOLLOW ? (outer && !inner) : outer;
    end

endmodule
