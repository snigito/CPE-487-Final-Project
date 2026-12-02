module bat_n_ball (
    input  logic        v_sync,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,

    output logic        red,
    output logic        green,
    output logic        blue,

    output logic [7:0]  hits        // successful hits since the last serve
);

    localparam int ARROW_W = 40;
    localparam int ARROW_H = 40;

    logic StaticARROW1_on;
    logic StaticARROW2_on;
    logic StaticARROW3_on;
    logic StaticARROW4_on;
    
    logic MovingARROW1_on;  
    logic MovingARROW2_on;
    logic MovingARROW3_on;
    logic MovingARROW4_on;
    
    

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
    
    //Might be removed later if not needed or displayed to 8 figure display for score count
    logic [7:0]  hit_count = '0;     // hit counter
    assign hits = hit_count;         // send hit count up to pong.sv

    //------------------------------------------------------------------
    // color setup for all arrows
    //------------------------------------------------------------------
    assign red   = ~(StaticARROW1_on || StaticARROW2_on || StaticARROW3_on || StaticARROW4_on || MovingARROW3_on || MovingARROW4_on);
    assign green = ~(MovingARROW1_on || MovingARROW3_on);
    assign blue  = ~(MovingARROW2_on || MovingARROW4_on );


    //------------------------------------------------------------------
    // Drawing for all arrows
    //------------------------------------------------------------------
    always_comb begin : ArrowDraw
    
        //--------------------------------------------------------
        //-----------Static Arrow drawing-------------------------
        //--------------------------------------------------------
            if (
            (
                (pixel_row >= (ARROW_Y - ARROW_W/2)) &&
                (pixel_row <= (ARROW_Y + ARROW_W/2)) &&
                (pixel_col >= ARROW1_X) &&
                (pixel_col <= (ARROW1_X + ARROW_H))
            )
            ||
            (
                (pixel_col >= (ARROW1_X - ARROW_H)) &&
                (pixel_col <= ARROW1_X) &&
                (pixel_row >= (ARROW_Y - (pixel_col - ARROW1_X + ARROW_H))) &&
                (pixel_row <= (ARROW_Y + (pixel_col - ARROW1_X + ARROW_H)))
            )
        )
        
        begin
            StaticARROW1_on = 1'b1;
        end
        else begin
            StaticARROW1_on = 1'b0;
        end
    

        if (

            (
             (pixel_col >= (ARROW2_X - ARROW_W/2)) &&
             (pixel_col <= (ARROW2_X + ARROW_W/2)) &&
             (pixel_row >= (ARROW_Y - ARROW_H)) &&
             (pixel_row <= ARROW_Y)
            )
         ||

         (
              (pixel_row >= ARROW_Y) &&
              (pixel_row <= (ARROW_Y + ARROW_H)) &&
              (pixel_col >= (ARROW2_X - (ARROW_Y + ARROW_H - pixel_row))) &&
              (pixel_col <= (ARROW2_X + (ARROW_Y + ARROW_H - pixel_row)))
            )
        )

        begin
            StaticARROW2_on = 1'b1;
        end
        else begin
            StaticARROW2_on = 1'b0;
        end
        
       if (
            (
                (pixel_col >= (ARROW3_X - ARROW_W/2)) &&
                (pixel_col <= (ARROW3_X + ARROW_W/2)) &&
                (pixel_row >= ARROW_Y) &&
                (pixel_row <= (ARROW_Y + ARROW_H))
            )
            ||
            (
                (pixel_row >= (ARROW_Y - ARROW_H)) &&
                (pixel_row <= ARROW_Y) &&
                (pixel_col >= (ARROW3_X - (pixel_row - ARROW_Y + ARROW_H))) &&
                (pixel_col <= (ARROW3_X + (pixel_row - ARROW_Y + ARROW_H)))
            )
        )

        begin
            StaticARROW3_on = 1'b1;
        end
        else begin
            StaticARROW3_on = 1'b0;
        end
        
        if (

         (
               (pixel_row >= (ARROW_Y - ARROW_W/2)) &&
               (pixel_row <= (ARROW_Y + ARROW_W/2)) &&
               (pixel_col >= (ARROW4_X - ARROW_H)) &&
               (pixel_col <= ARROW4_X)
         )
         ||

         (
             (pixel_col >= ARROW4_X) &&
             (pixel_col <= (ARROW4_X + ARROW_H)) &&
             (pixel_row >= (ARROW_Y - (ARROW4_X + ARROW_H - pixel_col))) &&
             (pixel_row <= (ARROW_Y + (ARROW4_X + ARROW_H - pixel_col)))
            )
        )
        begin
            StaticARROW4_on = 1'b1;
        end
        else begin
            StaticARROW4_on = 1'b0;
        end
        
        //--------------------------------------------------------
        //-----------Moving Arrow drawing-------------------------
        //--------------------------------------------------------

            if (
            (
                (pixel_row >= (MovingARROW1_Y - ARROW_W/2)) &&
                (pixel_row <= (MovingARROW1_Y + ARROW_W/2)) &&
                (pixel_col >= MovingARROW1_X) &&
                (pixel_col <= (MovingARROW1_X + ARROW_H))
            )
            ||
            (
                (pixel_col >= (MovingARROW1_X - ARROW_H)) &&
                (pixel_col <= MovingARROW1_X) &&
                (pixel_row >= (MovingARROW1_Y - (pixel_col - ARROW1_X + ARROW_H))) &&
                (pixel_row <= (MovingARROW1_Y + (pixel_col - ARROW1_X + ARROW_H)))
            )
        )
        begin
            MovingARROW1_on = 1'b1;
        end
        else begin
            MovingARROW1_on = 1'b0;
        end
        
        if (

            (
             (pixel_col >= (MovingARROW2_X - ARROW_W/2)) &&
             (pixel_col <= (MovingARROW2_X + ARROW_W/2)) &&
             (pixel_row >= (MovingARROW2_Y - ARROW_H)) &&
             (pixel_row <= MovingARROW2_Y)
            )
         ||

         (
              (pixel_row >=  MovingARROW2_Y) &&
              (pixel_row <= (MovingARROW2_Y + ARROW_H)) &&
              (pixel_col >= (MovingARROW2_X - (MovingARROW2_Y + ARROW_H - pixel_row))) &&
              (pixel_col <= (MovingARROW2_X + (MovingARROW2_Y + ARROW_H - pixel_row)))
            )
        )
        begin
            MovingARROW2_on = 1'b1;
        end
        else begin
            MovingARROW2_on = 1'b0;
        end
        
       if (
            (
                (pixel_col >= (MovingARROW3_X - ARROW_W/2)) &&
                (pixel_col <= (MovingARROW3_X + ARROW_W/2)) &&
                (pixel_row >= MovingARROW3_Y) &&
                (pixel_row <= (MovingARROW2_Y + ARROW_H))
            )
            ||
            (
                (pixel_row >= (MovingARROW3_Y - ARROW_H)) &&
                (pixel_row <= MovingARROW3_Y) &&
                (pixel_col >= (MovingARROW3_X - (pixel_row - MovingARROW3_Y + ARROW_H))) &&
                (pixel_col <= (MovingARROW3_X + (pixel_row - MovingARROW3_Y + ARROW_H)))
            )
        )
        begin
            MovingARROW3_on = 1'b1;
        end
        else begin
            MovingARROW3_on = 1'b0;
        end
    
if (
    // Rectangle (shaft)
    (
        (pixel_row >= (MovingARROW4_Y - ARROW_W/2)) &&
        (pixel_row <= (MovingARROW4_Y + ARROW_W/2)) &&
        (pixel_col >= (MovingARROW4_X - ARROW_H)) &&
        (pixel_col <= MovingARROW4_X)
    )
    ||

    (
        (pixel_col >= MovingARROW4_X) &&
        (pixel_col <= (MovingARROW4_X + ARROW_H)) &&
        (pixel_row >= (MovingARROW4_Y - (MovingARROW4_X + ARROW_H - pixel_col))) &&
        (pixel_row <= (MovingARROW4_Y + (MovingARROW4_X + ARROW_H - pixel_col)))
    )
)
        begin
            MovingARROW4_on = 1'b1;
        end
        else begin
            MovingARROW4_on = 1'b0;
        end
        
     end   

    //------------------------------------------------------------------
    // process to move all moving arrows once every frame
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