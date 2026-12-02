module bat_n_ball (
    input  logic        v_sync,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic        red,
    output logic        green,
    output logic        blue,

    output logic [7:0]  hits        // score, goes up to pong.sv (filled in by Goal 3)
);

    //------------------------------------------------------------------
    // Layout (800 x 600 screen)
    //------------------------------------------------------------------
    localparam int ARROW_SIZE = 40;    // half width of every arrow (old ARROW_W / ARROW_H)
    localparam int TARGET_Y   = 100;   // row of the target arrows and the hit line (old ARROW_Y)

    // lanes in DDR order: left, down, up, right (centered on the screen)
    localparam int LEFT_X  = 175;
    localparam int DOWN_X  = 325;
    localparam int UP_X    = 475;
    localparam int RIGHT_X = 625;

    // hit line (the "barrier" the arrows cross)
    localparam int LINE_HALF  = 1;                          // 2*LINE_HALF+1 = 3 px thick
    localparam int LINE_LEFT  = LEFT_X  - ARROW_SIZE - 25;  // a little wider than the lanes
    localparam int LINE_RIGHT = RIGHT_X + ARROW_SIZE + 25;

    // moving arrows
    localparam int SPEED      = 3;                  // pixels per frame, 60 frames per second
    localparam int HIT_WINDOW = 20;                 // +/- pixels from the line that count as on time
    localparam int SPAWN_Y    = 600 + ARROW_SIZE;   // just below the screen
    localparam int GAP        = 171;                // 171 px / 3 px per frame = 57 frames, about 1 s
                                                    // between lanes so arrows arrive one at a time

    logic [3:0] target_on;    // pixel is on a target arrow   [0]=left [1]=down [2]=up [3]=right
    logic [3:0] moving_on;    // pixel is on a moving arrow
    logic [3:0] in_zone;      // moving arrow is inside the hit window
    logic       line_on;      // pixel is on the hit line

    // hit counter, Goal 3 will add to this
    logic [7:0] hit_count = '0;
    assign hits = hit_count;

    //------------------------------------------------------------------
    // Target arrows: hollow outlines that never move.
    // Each one sits in its lane, centered on the hit line.
    //------------------------------------------------------------------

    // left target: outline arrow pointing left
    arrow_shape #(.SIZE(ARROW_SIZE), .DIR(0), .HOLLOW(1'b1)) target_left (  // DIR 0 = left, HOLLOW = outline only
        .pixel_row(pixel_row), .pixel_col(pixel_col),                       // the pixel being drawn right now
        .x(12'(LEFT_X)), .y(12'(TARGET_Y)),                                 // center: left lane, on the hit line
        .on(target_on[0])                                                   // 1 = pixel is on this target
    );

    // down target: outline arrow pointing down
    arrow_shape #(.SIZE(ARROW_SIZE), .DIR(1), .HOLLOW(1'b1)) target_down (  // DIR 1 = down
        .pixel_row(pixel_row), .pixel_col(pixel_col),                       // the pixel being drawn right now
        .x(12'(DOWN_X)), .y(12'(TARGET_Y)),                                 // center: down lane, on the hit line
        .on(target_on[1])                                                   // 1 = pixel is on this target
    );

    // up target: outline arrow pointing up
    arrow_shape #(.SIZE(ARROW_SIZE), .DIR(2), .HOLLOW(1'b1)) target_up (    // DIR 2 = up
        .pixel_row(pixel_row), .pixel_col(pixel_col),                       // the pixel being drawn right now
        .x(12'(UP_X)), .y(12'(TARGET_Y)),                                   // center: up lane, on the hit line
        .on(target_on[2])                                                   // 1 = pixel is on this target
    );

    // right target: outline arrow pointing right
    arrow_shape #(.SIZE(ARROW_SIZE), .DIR(3), .HOLLOW(1'b1)) target_right ( // DIR 3 = right
        .pixel_row(pixel_row), .pixel_col(pixel_col),                       // the pixel being drawn right now
        .x(12'(RIGHT_X)), .y(12'(TARGET_Y)),                                // center: right lane, on the hit line
        .on(target_on[3])                                                   // 1 = pixel is on this target
    );

    //------------------------------------------------------------------
    // Moving arrows: one solid arrow per lane, sliding up from below
    // the screen through the hit line. Each lane starts GAP pixels
    // lower than the one before, so the arrows arrive one at a time.
    //------------------------------------------------------------------

    // left moving arrow: starts just below the screen, shows up first
    moving_arrow #(
        .X(LEFT_X), .DIR(0),                           // left lane, points left
        .SIZE(ARROW_SIZE), .SPEED(SPEED),              // same size as the targets, moves 3 px per frame
        .START_Y(SPAWN_Y),                             // starts just below the screen
        .TARGET_Y(TARGET_Y), .HIT_WINDOW(HIT_WINDOW)   // where the line is, how close counts as a hit
    ) move_left (
        .v_sync(v_sync),                               // moves once per frame
        .pixel_row(pixel_row), .pixel_col(pixel_col),  // the pixel being drawn right now
        .arrow_on(moving_on[0]),                       // 1 = pixel is on this arrow
        .in_zone(in_zone[0])                           // 1 = arrow is close enough to hit
    );

    // down moving arrow: starts 1 GAP lower, shows up about 1 s after left
    moving_arrow #(
        .X(DOWN_X), .DIR(1),                           // down lane, points down
        .SIZE(ARROW_SIZE), .SPEED(SPEED),              // same size as the targets, moves 3 px per frame
        .START_Y(SPAWN_Y + GAP),                       // starts 171 px lower than left
        .TARGET_Y(TARGET_Y), .HIT_WINDOW(HIT_WINDOW)   // where the line is, how close counts as a hit
    ) move_down (
        .v_sync(v_sync),                               // moves once per frame
        .pixel_row(pixel_row), .pixel_col(pixel_col),  // the pixel being drawn right now
        .arrow_on(moving_on[1]),                       // 1 = pixel is on this arrow
        .in_zone(in_zone[1])                           // 1 = arrow is close enough to hit
    );

    // up moving arrow: starts 2 GAPs lower, shows up about 2 s after left
    moving_arrow #(
        .X(UP_X), .DIR(2),                             // up lane, points up
        .SIZE(ARROW_SIZE), .SPEED(SPEED),              // same size as the targets, moves 3 px per frame
        .START_Y(SPAWN_Y + 2 * GAP),                   // starts 342 px lower than left
        .TARGET_Y(TARGET_Y), .HIT_WINDOW(HIT_WINDOW)   // where the line is, how close counts as a hit
    ) move_up (
        .v_sync(v_sync),                               // moves once per frame
        .pixel_row(pixel_row), .pixel_col(pixel_col),  // the pixel being drawn right now
        .arrow_on(moving_on[2]),                       // 1 = pixel is on this arrow
        .in_zone(in_zone[2])                           // 1 = arrow is close enough to hit
    );

    // right moving arrow: starts 3 GAPs lower, shows up about 3 s after left
    moving_arrow #(
        .X(RIGHT_X), .DIR(3),                          // right lane, points right
        .SIZE(ARROW_SIZE), .SPEED(SPEED),              // same size as the targets, moves 3 px per frame
        .START_Y(SPAWN_Y + 3 * GAP),                   // starts 513 px lower than left
        .TARGET_Y(TARGET_Y), .HIT_WINDOW(HIT_WINDOW)   // where the line is, how close counts as a hit
    ) move_right (
        .v_sync(v_sync),                               // moves once per frame
        .pixel_row(pixel_row), .pixel_col(pixel_col),  // the pixel being drawn right now
        .arrow_on(moving_on[3]),                       // 1 = pixel is on this arrow
        .in_zone(in_zone[3])                           // 1 = arrow is close enough to hit
    );

    //------------------------------------------------------------------
    // Hit line across all four lanes at TARGET_Y
    //------------------------------------------------------------------
    assign line_on = (pixel_row >= TARGET_Y - LINE_HALF) &&
                     (pixel_row <= TARGET_Y + LINE_HALF) &&
                     (pixel_col >= LINE_LEFT) &&
                     (pixel_col <= LINE_RIGHT);

    //------------------------------------------------------------------
    // Colors on a black background. Higher lines draw on top.
    //   moving arrows : left magenta, down cyan, up green, right red
    //   target arrows : white outline
    //   hit line      : yellow, turns white while any arrow is in the hit window
    //------------------------------------------------------------------
    always_comb begin : ArrowColor
        if      (moving_on[0]) {red, green, blue} = 3'b101;               // left  : magenta
        else if (moving_on[1]) {red, green, blue} = 3'b011;               // down  : cyan
        else if (moving_on[2]) {red, green, blue} = 3'b010;               // up    : green
        else if (moving_on[3]) {red, green, blue} = 3'b100;               // right : red
        else if (|target_on)   {red, green, blue} = 3'b111;               // targets : white
        else if (line_on)      {red, green, blue} = (|in_zone) ? 3'b111   // line : white in window
                                                               : 3'b110;  //        yellow otherwise
        else                   {red, green, blue} = 3'b000;               // background : black
    end

endmodule
