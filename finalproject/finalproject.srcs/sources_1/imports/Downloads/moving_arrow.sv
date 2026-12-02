//------------------------------------------------------------------
// moving_arrow  (Goal 2)
// One arrow that slides up its lane, one step every frame.
// When the arrow leaves the top of the screen, it jumps back
// below the bottom and comes up again.
//
// in_zone = 1 while the arrow is close to the hit line.
// For Goal 3, a hit = in_zone AND the matching pad arrow pressed.
//------------------------------------------------------------------
module moving_arrow #(
    parameter int X          = 175,  // column of the lane (the arrow never moves sideways)
    parameter int DIR        = 2,    // which way the arrow points: 0 left, 1 down, 2 up, 3 right
    parameter int SIZE       = 40,   // half the arrow size (same as the targets)
    parameter int SPEED      = 3,    // pixels the arrow moves up each frame
    parameter int START_Y    = 640,  // row where the arrow starts (bigger = farther below the screen = shows up later)
    parameter int TARGET_Y   = 100,  // row of the hit line
    parameter int HIT_WINDOW = 20    // how many pixels above or below the line still count as on time
) (
    input  logic        v_sync,      // pulses once per frame (60 times a second)
    input  logic [10:0] pixel_row,   // row of the pixel being drawn right now
    input  logic [10:0] pixel_col,   // column of the pixel being drawn right now

    output logic        arrow_on,    // 1 = this pixel is part of the arrow
    output logic        in_zone      // 1 = the arrow is close enough to the line to hit
);

    localparam int SCREEN_H = 600;               // the screen is 600 rows tall
    localparam int SPAWN_Y  = SCREEN_H + SIZE;   // 640: the whole arrow sits just below the screen

    // row of the arrow's center, signed so the arrow can go above row 0 (off the top)
    logic signed [11:0] arrow_y = 12'(START_Y);

    //------------------------------------------------------------------
    // move the arrow once per frame
    //------------------------------------------------------------------
    always_ff @(posedge v_sync) begin : move      // runs once every frame
        if (arrow_y < -SIZE) begin                 // the whole arrow has left the top of the screen
            arrow_y <= 12'(SPAWN_Y);               // put the arrow back just below the screen
        end
        else begin
            arrow_y <= arrow_y - 12'(SPEED);       // move up SPEED pixels (smaller row = higher on screen)
        end
    end

    //------------------------------------------------------------------
    // is the arrow close to the hit line?
    //------------------------------------------------------------------
    assign in_zone = (arrow_y >= TARGET_Y - HIT_WINDOW) &&   // no more than 20 pixels above the line
                     (arrow_y <= TARGET_Y + HIT_WINDOW);     // and no more than 20 pixels below the line

    //------------------------------------------------------------------
    // draw a solid arrow at (X, arrow_y)
    //------------------------------------------------------------------
    arrow_shape #(
        .SIZE  (SIZE),        // same size as the targets
        .DIR   (DIR),         // same direction as this lane
        .HOLLOW(1'b0)         // solid, not an outline
    ) shape (
        .pixel_row(pixel_row),
        .pixel_col(pixel_col),
        .x        (12'(X)),   // center column = the lane
        .y        (arrow_y),  // center row = changes every frame
        .on       (arrow_on)  // 1 = color this pixel
    );

endmodule
