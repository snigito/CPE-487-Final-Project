module arrows (
    input  logic        v_sync,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,
    input  logic        start_game,

    output logic        red,
    output logic        green,
    output logic        blue,

    output logic [7:0]  hits        // successful hits since the last serve
);

    localparam int arrowWidth = 40;
    localparam int arrowHeight = 40;

    logic staticLeftArrow_on;
    logic staticDownArrow_on;
    logic staticUpArrow_on;
    logic staticRightArrow_on;
    
    logic movingLeftArrow_on;  
    logic movingDownArrow_on;
    logic movingUpArrow_on;
    logic movingRightArrow_on;   

    // Arrow lane X positions
    localparam logic [10:0] leftArrow_X = 11'd150;
    localparam logic [10:0] downArrow_X = 11'd300;
    localparam logic [10:0] upArrow_X = 11'd450;
    localparam logic [10:0] rightArrow_X = 11'd600;    

    // Static arrow Y positions
    localparam logic [10:0] staticArrow_Y = 11'd100;
    
    // Moving arrow Y positions
    logic [10:0] movingLeftArrow_Y = 11'd100;
    logic [10:0] movingDownArrow_Y = 11'd200;
    logic [10:0] movingUpArrow_Y = 11'd300;
    logic [10:0] movingRightArrow_Y = 11'd400;
    
    //Might be removed later if not needed or displayed to 8 figure display for score count
    logic [7:0] hit_count = '0;     // hit counter
    assign hits = hit_count;         // send hit count up to pong.sv

    //------------------------------------------------------------------
    // color setup for all arrows
    //------------------------------------------------------------------
    assign red   = ~(staticLeftArrow_on || staticDownArrow_on || staticUpArrow_on || staticRightArrow_on || movingUpArrow_on || movingRightArrow_on);
    assign green = ~(movingLeftArrow_on || movingUpArrow_on);
    assign blue  = ~(movingDownArrow_on || movingRightArrow_on );


    //------------------------------------------------------------------
    // Drawing for all arrows
    //------------------------------------------------------------------
    always_comb begin : ArrowDraw
    
        //--------------------------------------------------------
        //-----------Static Arrow drawing-------------------------
        //--------------------------------------------------------
        if (((pixel_row >= (staticArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (staticArrow_Y + arrowWidth/2)) &&
             (pixel_col >= leftArrow_X) &&
             (pixel_col <= (leftArrow_X + arrowHeight))
           )||(
             (pixel_col >= (leftArrow_X - arrowHeight)) &&
             (pixel_col <= leftArrow_X) &&
             (pixel_row >= (staticArrow_Y - (pixel_col - leftArrow_X + arrowHeight))) &&
             (pixel_row <= (staticArrow_Y + (pixel_col - leftArrow_X + arrowHeight)))))
        
        begin
            staticLeftArrow_on = 1'b1;
        end
        else begin
            staticLeftArrow_on = 1'b0;
        end
    
        if (((pixel_col >= (downArrow_X - arrowWidth/2)) &&
             (pixel_col <= (downArrow_X + arrowWidth/2)) &&
             (pixel_row >= (staticArrow_Y - arrowHeight)) &&
             (pixel_row <= staticArrow_Y)
           )||(
             (pixel_row >= staticArrow_Y) &&
             (pixel_row <= (staticArrow_Y + arrowHeight)) &&
             (pixel_col >= (downArrow_X - (staticArrow_Y + arrowHeight - pixel_row))) &&
             (pixel_col <= (downArrow_X + (staticArrow_Y + arrowHeight - pixel_row)))))

        begin
            staticDownArrow_on = 1'b1;
        end
        else begin
            staticDownArrow_on = 1'b0;
        end
        
        if (((pixel_col >= (upArrow_X - arrowWidth/2)) &&
             (pixel_col <= (upArrow_X + arrowWidth/2)) &&
             (pixel_row >= staticArrow_Y) &&
             (pixel_row <= (staticArrow_Y + arrowHeight))
           )||(
             (pixel_row >= (staticArrow_Y - arrowHeight)) &&
             (pixel_row <= staticArrow_Y) &&
             (pixel_col >= (upArrow_X - (pixel_row - staticArrow_Y + arrowHeight))) &&
             (pixel_col <= (upArrow_X + (pixel_row - staticArrow_Y + arrowHeight)))))

        begin
            staticUpArrow_on = 1'b1;
        end
        else begin
            staticUpArrow_on = 1'b0;
        end
        
        if (((pixel_row >= (staticArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (staticArrow_Y + arrowWidth/2)) &&
             (pixel_col >= (rightArrow_X - arrowHeight)) &&
             (pixel_col <= rightArrow_X)
           )||(
             (pixel_col >= rightArrow_X) &&
             (pixel_col <= (rightArrow_X + arrowHeight)) &&
             (pixel_row >= (staticArrow_Y - (rightArrow_X + arrowHeight - pixel_col))) &&
             (pixel_row <= (staticArrow_Y + (rightArrow_X + arrowHeight - pixel_col)))))
                    
        begin
            staticRightArrow_on = 1'b1;
        end
        else begin
            staticRightArrow_on = 1'b0;
        end
        
        //--------------------------------------------------------
        //-----------Moving Arrow drawing-------------------------
        //--------------------------------------------------------

        if (((pixel_row >= (movingLeftArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (movingLeftArrow_Y + arrowWidth/2)) &&
             (pixel_col >= leftArrow_X) &&
             (pixel_col <= (leftArrow_X + arrowHeight))
           )||(
             (pixel_col >= (leftArrow_X - arrowHeight)) &&
             (pixel_col <= leftArrow_X) &&
             (pixel_row >= (movingLeftArrow_Y - (pixel_col - leftArrow_X + arrowHeight))) &&
             (pixel_row <= (movingLeftArrow_Y + (pixel_col - leftArrow_X + arrowHeight)))))
        
        begin
            movingLeftArrow_on = 1'b1;
        end
        else begin
            movingLeftArrow_on = 1'b0;
        end
        
        if (((pixel_col >= (downArrow_X - arrowWidth/2)) &&
             (pixel_col <= (downArrow_X + arrowWidth/2)) &&
             (pixel_row >= (movingDownArrow_Y - arrowHeight)) &&
             (pixel_row <= movingDownArrow_Y)
           )||(
             (pixel_row >=  movingDownArrow_Y) &&
             (pixel_row <= (movingDownArrow_Y + arrowHeight)) &&
             (pixel_col >= (downArrow_X - (movingDownArrow_Y + arrowHeight - pixel_row))) &&
             (pixel_col <= (downArrow_X + (movingDownArrow_Y + arrowHeight - pixel_row)))))
        
        begin
            movingDownArrow_on = 1'b1;
        end
        else begin
            movingDownArrow_on = 1'b0;
        end
        
        if (((pixel_col >= (upArrow_X - arrowWidth/2)) &&
             (pixel_col <= (upArrow_X + arrowWidth/2)) &&
             (pixel_row >= movingUpArrow_Y) &&
             (pixel_row <= (movingUpArrow_Y + arrowHeight))
           )||(
             (pixel_row >= (movingUpArrow_Y - arrowHeight)) &&
             (pixel_row <= movingUpArrow_Y) &&
             (pixel_col >= (upArrow_X - (pixel_row - movingUpArrow_Y + arrowHeight))) &&
             (pixel_col <= (upArrow_X + (pixel_row - movingUpArrow_Y + arrowHeight)))))
        
        begin
            movingUpArrow_on = 1'b1;
        end
        else begin
            movingUpArrow_on = 1'b0;
        end
    
        if (((pixel_row >= (movingRightArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (movingRightArrow_Y + arrowWidth/2)) &&
             (pixel_col >= (rightArrow_X - arrowHeight)) &&
             (pixel_col <= rightArrow_X)
           )||(
             (pixel_col >= rightArrow_X) &&
             (pixel_col <= (rightArrow_X + arrowHeight)) &&
             (pixel_row >= (movingRightArrow_Y - (rightArrow_X + arrowHeight - pixel_col))) &&
             (pixel_row <= (movingRightArrow_Y + (rightArrow_X + arrowHeight - pixel_col)))))
            
        begin
            movingRightArrow_on = 1'b1;
        end
        else begin
            movingRightArrow_on = 1'b0;
        end
     end   

    //------------------------------------------------------------------
    // process to move all moving arrows once every frame
    // (i.e., once every vsync pulse)
    //------------------------------------------------------------------
    
    always_ff @(posedge v_sync) begin : movingArrows

       if(movingLeftArrow_Y < 11'd100) begin
            movingLeftArrow_Y <= 11'd500;
        end
        else begin
            movingLeftArrow_Y -= 3;
        end
        
        if(movingDownArrow_Y < 11'd100) begin
            movingDownArrow_Y <= 11'd500;
        end
        else begin
            movingDownArrow_Y -= 3;
        end
        
        if(movingUpArrow_Y < 11'd100) begin
            movingUpArrow_Y <= 11'd500;
        end
        else begin
            movingUpArrow_Y -= 3;
        end
        
        if(movingRightArrow_Y < 11'd100) begin
            movingRightArrow_Y <= 11'd500;
        end
        else begin
            movingRightArrow_Y -= 3;
        end
        
    end
   
endmodule