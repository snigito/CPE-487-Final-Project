module arrows (
    input  logic        v_sync,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,
    input  logic        startGame,
    input  logic        leftPress,
    input  logic        rightPress,
    input  logic        upPress,
    input  logic        downPress,

    output logic        red,
    output logic        green,
    output logic        blue,

    output logic [7:0]  hit_count = 8'd0       // successful hits since the last serve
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
    logic [10:0] movingLeftArrow_Y = 11'd0;
    logic [10:0] movingDownArrow_Y = 11'd0;
    logic [10:0] movingUpArrow_Y = 11'd0;
    logic [10:0] movingRightArrow_Y = 11'd0;
    
    
    // Timers 
    logic [10:0] leftArrowTimer = 11'd0;
    logic [10:0] upArrowTimer = 11'd0;
    logic [10:0] downArrowTimer = 11'd0;
    logic [10:0] rightArrowTimer = 11'd0;
    
    
    //Might be removed later if not needed or displayed to 8 figure display for score count
    
    logic gameOn = 1'b0;

    //------------------------------------------------------------------
    // color setup for all arrows
    //------------------------------------------------------------------
    assign red   = ~(staticLeftArrow_on || staticDownArrow_on || staticUpArrow_on || staticRightArrow_on || movingUpArrow_on || movingRightArrow_on);
    assign green = ~(movingLeftArrow_on || movingUpArrow_on);
    assign blue  = ~(movingDownArrow_on || movingRightArrow_on);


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

        if (movingLeftArrow_Y != 0 && (((pixel_row >= (movingLeftArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (movingLeftArrow_Y + arrowWidth/2)) &&
             (pixel_col >= leftArrow_X) &&
             (pixel_col <= (leftArrow_X + arrowHeight))
           )||(
             (pixel_col >= (leftArrow_X - arrowHeight)) &&
             (pixel_col <= leftArrow_X) &&
             (pixel_row >= (movingLeftArrow_Y - (pixel_col - leftArrow_X + arrowHeight))) &&
             (pixel_row <= (movingLeftArrow_Y + (pixel_col - leftArrow_X + arrowHeight))))))
        
        begin
            movingLeftArrow_on = 1'b1;
        end
        else begin
            movingLeftArrow_on = 1'b0;
        end
        
        if (movingDownArrow_Y != 0 && (((pixel_col >= (downArrow_X - arrowWidth/2)) &&
             (pixel_col <= (downArrow_X + arrowWidth/2)) &&
             (pixel_row >= (movingDownArrow_Y - arrowHeight)) &&
             (pixel_row <= movingDownArrow_Y)
           )||(
             (pixel_row >=  movingDownArrow_Y) &&
             (pixel_row <= (movingDownArrow_Y + arrowHeight)) &&
             (pixel_col >= (downArrow_X - (movingDownArrow_Y + arrowHeight - pixel_row))) &&
             (pixel_col <= (downArrow_X + (movingDownArrow_Y + arrowHeight - pixel_row))))))
        
        begin
            movingDownArrow_on = 1'b1;
        end
        else begin
            movingDownArrow_on = 1'b0;
        end
        
        if (movingUpArrow_Y != 0 && (((pixel_col >= (upArrow_X - arrowWidth/2)) &&
             (pixel_col <= (upArrow_X + arrowWidth/2)) &&
             (pixel_row >= movingUpArrow_Y) &&
             (pixel_row <= (movingUpArrow_Y + arrowHeight))
           )||(
             (pixel_row >= (movingUpArrow_Y - arrowHeight)) &&
             (pixel_row <= movingUpArrow_Y) &&
             (pixel_col >= (upArrow_X - (pixel_row - movingUpArrow_Y + arrowHeight))) &&
             (pixel_col <= (upArrow_X + (pixel_row - movingUpArrow_Y + arrowHeight))))))
        
        begin
            movingUpArrow_on = 1'b1;
        end
        else begin
            movingUpArrow_on = 1'b0;
        end
    
        if (movingRightArrow_Y != 0 && (((pixel_row >= (movingRightArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (movingRightArrow_Y + arrowWidth/2)) &&
             (pixel_col >= (rightArrow_X - arrowHeight)) &&
             (pixel_col <= rightArrow_X)
           )||(
             (pixel_col >= rightArrow_X) &&
             (pixel_col <= (rightArrow_X + arrowHeight)) &&
             (pixel_row >= (movingRightArrow_Y - (rightArrow_X + arrowHeight - pixel_col))) &&
             (pixel_row <= (movingRightArrow_Y + (rightArrow_X + arrowHeight - pixel_col))))))
            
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
    
        if(movingLeftArrow_Y > 11'd3) begin
            movingLeftArrow_Y -= 3;
        end
        else begin
            movingLeftArrow_Y <= 11'd0;
        end
        
        if(movingDownArrow_Y > 11'd3) begin
            movingDownArrow_Y -= 3;
        end
        else begin
            movingDownArrow_Y <= 11'd0;
        end
        
        if(movingUpArrow_Y > 11'd3) begin
            movingUpArrow_Y -= 3;
        end
        else begin
            movingUpArrow_Y <= 11'd0;
        end
        
        if(movingRightArrow_Y > 11'd3) begin
            movingRightArrow_Y -= 3;
        end
        else begin
            movingRightArrow_Y <= 11'd0;
        end
        
        //-------------------------------
        //---------Game Logic------------
        //-------------------------------
        
        if(startGame && !gameOn) begin
            gameOn = 1'b1;
            
            hit_count = 8'd0;
            
            //Set timers
            leftArrowTimer <= 11'd20;
            rightArrowTimer <= 11'd50;
            upArrowTimer <= 11'd100;
            downArrowTimer <= 11'd130;
        end
        
        // Check if timer is active or not
        if(leftArrowTimer != 0) begin
            // Check if timer is ready to finish 
            if(leftArrowTimer == 1) begin
                // Move arrow and deactivate timer
                movingLeftArrow_Y <= 11'd550;
                leftArrowTimer <= 0;
            end
            else begin 
                // Decrement timer
                leftArrowTimer <= leftArrowTimer - 1; 
            end
        end
        
        // Check if timer is active or not
        if(rightArrowTimer != 0) begin
            // Check if timer is ready to finish 
            if(rightArrowTimer == 1) begin
                // Move arrow and deactivate timer
                movingRightArrow_Y <= 11'd550;
                rightArrowTimer <= 0;
            end
            else begin 
                // Decrement timer
                rightArrowTimer <= rightArrowTimer - 1; 
            end
        end
        
        // Check if timer is active or not
        if(upArrowTimer != 0) begin
            // Check if timer is ready to finish 
            if(upArrowTimer == 1) begin
                // Move arrow and deactivate timer
                movingUpArrow_Y <= 11'd550;
                upArrowTimer <= 0;
            end
            else begin 
                // Decrement timer
                upArrowTimer <= upArrowTimer - 1; 
            end
        end
        
        // Check if timer is active or not
        if(downArrowTimer != 0) begin
            // Check if timer is ready to finish 
            if(downArrowTimer == 1) begin
                // Move arrow and deactivate timer
                movingDownArrow_Y <= 11'd550;
                downArrowTimer <= 0;
            end
            else begin 
                // Decrement timer
                downArrowTimer <= downArrowTimer - 1; 
            end
        end 
        // make sure to add if all timers are 0 then game_on -> 0
            
       if (leftPress &&
            movingLeftArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
            movingLeftArrow_Y <= (staticArrow_Y + arrowWidth / 2)) begin
            hit_count <= hit_count + 8'd1;
            movingLeftArrow_Y <= 11'd1;

       end
       if (rightPress &&
            movingRightArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
            movingRightArrow_Y <= (staticArrow_Y + arrowWidth / 2)) begin
            hit_count <= hit_count + 8'd1;
            movingRightArrow_Y <= 11'd1;
       end
        
       if (downPress &&
            movingDownArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
            movingDownArrow_Y <= (staticArrow_Y + arrowWidth / 2)) begin
            hit_count <= hit_count + 8'd1;
            movingDownArrow_Y <= 11'd1;
       end
       if (upPress &&
            movingUpArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
            movingUpArrow_Y <= (staticArrow_Y + arrowWidth / 2)) begin
            hit_count <= hit_count + 8'd1;
            movingUpArrow_Y <= 11'd1;
       end   
        
        if(!startGame && leftArrowTimer == 0 && rightArrowTimer == 0 && upArrowTimer == 0 && downArrowTimer == 0) begin
            gameOn = 1'b0;
        end
                   
    end

    
endmodule