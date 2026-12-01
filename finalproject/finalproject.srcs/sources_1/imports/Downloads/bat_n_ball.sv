module bat_n_ball (
    input  logic        v_sync,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic        red,
    output logic        green,
    output logic        blue,

    output logic [7:0]  hits        // successful hits since the last serve
);

    localparam int ARROW_W = 40;  // starting bat half-width, doubled from 20
    localparam int ARROW_H = 40;   // bat height in pixels

    localparam logic [10:0] BALL_SPEED = 11'd6; // distance ball moves each frame

    logic ARROW1_on;               // indicates whether bat at over current pixel position
    logic ARROW2_on;
    logic ARROW3_on;
    logic ARROW4_on;
    
    logic MovingARROW1_on;               // indicates whether bat at over current pixel position
    logic MovingARROW2_on;
    logic MovingARROW3_on;
    logic MovingARROW4_on;

    logic game_on = 1'b0;       // indicates whether ball is in play
    

    // Static arrow positions
    localparam logic [10:0] ARROW_Y = 11'd100;
    localparam logic [10:0] ARROW1_X = 11'd150;
    localparam logic [10:0] ARROW2_X = 11'd300;
    localparam logic [10:0] ARROW3_X = 11'd450;
    localparam logic [10:0] ARROW4_X = 11'd600;
    
    
    //Moving arrow psotions
    localparam logic [10:0] MovingARROW1_X = 11'd150;
    logic [10:0] MovingARROW1_Y = 11'd100;
    
    localparam logic [10:0] MovingARROW2_X = 11'd300;
    logic [10:0] MovingARROW2_Y = 11'd100;
    
    localparam logic [10:0] MovingARROW3_X = 11'd450;
    logic [10:0] MovingARROW3_Y = 11'd100;
    
    localparam logic [10:0] MovingARROW4_X = 11'd600;
    logic [10:0] MovingARROW4_Y = 11'd100;



    logic [7:0]  hit_count = '0;     // hit counter

    assign hits = hit_count;         // send hit count up to pong.sv

    //------------------------------------------------------------------
    // color setup for red ball and cyan bat on white background
    //------------------------------------------------------------------
    assign red   = ~(ARROW1_on || ARROW2_on ||ARROW3_on || ARROW4_on || MovingARROW3_on || MovingARROW4_on);
    assign green = ~(MovingARROW1_on || MovingARROW3_on);
    assign blue  = ~(MovingARROW2_on || MovingARROW4_on );


    //------------------------------------------------------------------
    // process to draw bat
    // set bat_on if current pixel address is covered by bat position
    // uses bat_w (current width) in place of the fixed BAT_W
    //------------------------------------------------------------------
    always_comb begin : ArrowDraw
    
        if ((((pixel_col >= (ARROW1_X - ARROW_W)) || (ARROW1_X <= ARROW_W)) &&
              (pixel_col <= (ARROW1_X + ARROW_W)) &&
              (pixel_row >= (ARROW_Y - ARROW_H)) &&
              (pixel_row <= (ARROW_Y + ARROW_H))))
        begin
            ARROW1_on = 1'b1;
        end
        else begin
            ARROW1_on = 1'b0;
        end
    

        if ((((pixel_col >= (ARROW2_X - ARROW_W)) || (ARROW1_X <= ARROW_W)) &&
              (pixel_col <= (ARROW2_X + ARROW_W)) &&
              (pixel_row >= (ARROW_Y - ARROW_H)) &&
              (pixel_row <= (ARROW_Y + ARROW_H))))
        begin
            ARROW2_on = 1'b1;
        end
        else begin
            ARROW2_on = 1'b0;
        end
        

        if ((((pixel_col >= (ARROW3_X - ARROW_W)) || (ARROW3_X <= ARROW_W)) &&
              (pixel_col <= (ARROW3_X + ARROW_W)) &&
              (pixel_row >= (ARROW_Y - ARROW_H)) &&
              (pixel_row <= (ARROW_Y + ARROW_H))))
        begin
            ARROW3_on = 1'b1;
        end
        else begin
            ARROW3_on = 1'b0;
        end
        

        if ((((pixel_col >= (ARROW4_X - ARROW_W)) || (ARROW4_X <= ARROW_W)) &&
              (pixel_col <= (ARROW4_X + ARROW_W)) &&
              (pixel_row >= (ARROW_Y - ARROW_H)) &&
              (pixel_row <= (ARROW_Y + ARROW_H))))
        begin
            ARROW4_on = 1'b1;
        end
        else begin
            ARROW4_on = 1'b0;
        end
        
        //--------------------------------------------------------
        //-----------Moving Arrow drawing-------------------------
        //--------------------------------------------------------

        if ((((pixel_col >= (MovingARROW1_X - ARROW_W)) || (MovingARROW1_X <= ARROW_W)) &&
              (pixel_col <= (MovingARROW1_X + ARROW_W)) &&
              (pixel_row >= (MovingARROW1_Y - ARROW_H)) &&
              (pixel_row <= (MovingARROW1_Y + ARROW_H))))
        begin
            MovingARROW1_on = 1'b1;
        end
        else begin
            MovingARROW1_on = 1'b0;
        end
        
        if ((((pixel_col >= (MovingARROW2_X - ARROW_W)) || (MovingARROW2_X <= ARROW_W)) &&
              (pixel_col <= (MovingARROW2_X + ARROW_W)) &&
              (pixel_row >= (MovingARROW2_Y - ARROW_H)) &&
              (pixel_row <= (MovingARROW2_Y + ARROW_H))))
        begin
            MovingARROW2_on = 1'b1;
        end
        else begin
            MovingARROW2_on = 1'b0;
        end
        
        if ((((pixel_col >= (MovingARROW3_X - ARROW_W)) || (MovingARROW3_X <= ARROW_W)) &&
              (pixel_col <= (MovingARROW3_X + ARROW_W)) &&
              (pixel_row >= (MovingARROW3_Y - ARROW_H)) &&
              (pixel_row <= (MovingARROW3_Y + ARROW_H))))
        begin
            MovingARROW3_on = 1'b1;
        end
        else begin
            MovingARROW3_on = 1'b0;
        end
    
        if ((((pixel_col >= (MovingARROW4_X - ARROW_W)) || (MovingARROW4_X <= ARROW_W)) &&
              (pixel_col <= (MovingARROW4_X + ARROW_W)) &&
              (pixel_row >= (MovingARROW4_Y - ARROW_H)) &&
              (pixel_row <= (MovingARROW4_Y + ARROW_H))))
        begin
            MovingARROW4_on = 1'b1;
        end
        else begin
            MovingARROW4_on = 1'b0;
        end
        
     end   

    //------------------------------------------------------------------
    // process to move ball once every frame
    // (i.e., once every vsync pulse)
    //------------------------------------------------------------------

    
    always_ff @(posedge v_sync) begin : movingArrows

        if(MovingARROW1_Y < 11'd100) begin
            MovingARROW1_Y <= 11'd500;
        end
        else begin
            MovingARROW1_Y -= 3;
        end
        
        if(MovingARROW2_Y < 11'd100) begin
            MovingARROW2_Y <= 11'd500;
        end
        else begin
            MovingARROW2_Y -= 3;
        end
        
        if(MovingARROW3_Y < 11'd100) begin
            MovingARROW3_Y <= 11'd500;
        end
        else begin
            MovingARROW3_Y -= 3;
        end
        
        if(MovingARROW4_Y < 11'd100) begin
            MovingARROW4_Y <= 11'd500;
        end
        else begin
            MovingARROW4_Y -= 3;
        end
        
    end
    
endmodule