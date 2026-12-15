module arrows (

    input  logic        v_sync,
    input  logic [10:0] pixel_row,
    input  logic [10:0] pixel_col,
    input  logic        startGame,
    input  logic        selectButton,   // btnu
    input  logic        leftPress,
    input  logic        rightPress,
    input  logic        upPress,
    input  logic        downPress,
    
    output logic [3:0]  red,
    output logic [3:0]  green,
    output logic [3:0]  blue,

    output logic [7:0]  hit_count = 8'd0      
    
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
   
    // Second moving arrow Y positions
    logic [10:0] movingLeftArrow2_Y  = 11'd0;
    logic [10:0] movingRightArrow2_Y = 11'd0;
    logic [10:0] movingUpArrow2_Y    = 11'd0;
    logic [10:0] movingDownArrow2_Y  = 11'd0;
    
    // Timers 
    logic [10:0] leftArrowTimer = 11'd0;
    logic [10:0] upArrowTimer = 11'd0;
    logic [10:0] downArrowTimer = 11'd0;
    logic [10:0] rightArrowTimer = 11'd0;

    //4x10 array of 11-bit vectors
    logic [10:0] timerArray [10][4] = '{
        '{11'd50,  11'd100, 11'd150, 11'd200},
        '{11'd200, 11'd50,  11'd100, 11'd150},
        '{11'd100, 11'd200, 11'd50,  11'd150},
        '{11'd150, 11'd100, 11'd200, 11'd50},
        '{11'd200, 11'd150, 11'd50,  11'd100},
        '{11'd50,  11'd80,  11'd110, 11'd140},
        '{11'd50,  11'd150, 11'd150, 11'd50},
        '{11'd100, 11'd50,  11'd200, 11'd150},
        '{11'd150, 11'd200, 11'd100, 11'd50},
        '{11'd150, 11'd50,  11'd50,  11'd150}
        
    };
    
    // Random variable used to select the a sequence from the sequence matrix 
    int unsigned rnd;
    
    // Logic variable used to tell if the game is finished
    int endGame = 0;
    
    //c Checks to
    logic gameOn = 1'b0;
    
    // from I-Gringeri/FinalProjectCPE487 Attempt_1/song_controller.vhd lines 22-24, 27 and 34
    localparam logic [1:0] STATE_IDLE    = 2'b00;
    localparam logic [1:0] STATE_PLAYING = 2'b01;
    localparam logic [1:0] STATE_PAUSED  = 2'b10;
    logic [1:0] current_state = STATE_IDLE;
    logic [1:0] btn_prev = '0;
    logic [3:0] ddr_r, ddr_g, ddr_b;
    logic       ddr_vis;
    logic       start_text_on, start_banner_on;   // from start_text
    logic       pause_letters_on;                 // from pause_screen
    

    // from matthewjcho/doodle_jump doodle_jump.vhd line 38 and fsm.vhd lines 184-188
    logic S_red, S_green, S_blue;
    logic game_idle_state, game_running, game_pause_state;
    assign game_idle_state  = (current_state == STATE_IDLE);
    assign game_running     = (current_state == STATE_PLAYING);
    assign game_pause_state = (current_state == STATE_PAUSED);
    
    //------------------------------------------------------------------
    // color setup for all arrows
    //------------------------------------------------------------------
    assign S_red   = (staticLeftArrow_on || staticDownArrow_on || staticUpArrow_on || staticRightArrow_on || movingLeftArrow_on || movingRightArrow_on);
    assign S_green = (staticLeftArrow_on || staticDownArrow_on || staticUpArrow_on || staticRightArrow_on || movingDownArrow_on || movingUpArrow_on);
    assign S_blue  = (staticLeftArrow_on || staticDownArrow_on || staticUpArrow_on || staticRightArrow_on || movingDownArrow_on || movingUpArrow_on );
    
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
        
        //--------------------------------------------------------
        //-----------Moving Arrow drawing-------------------------
        //--------------------------------------------------------
    
        if ((movingLeftArrow_Y != 0 && (((pixel_row >= (movingLeftArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (movingLeftArrow_Y + arrowWidth/2)) &&
             (pixel_col >= leftArrow_X) &&
             (pixel_col <= (leftArrow_X + arrowHeight))
           )||(
             (pixel_col >= (leftArrow_X - arrowHeight)) &&
             (pixel_col <= leftArrow_X) &&
             (pixel_row >= (movingLeftArrow_Y - (pixel_col - leftArrow_X + arrowHeight))) &&
             (pixel_row <= (movingLeftArrow_Y + (pixel_col - leftArrow_X + arrowHeight)))))) ||
            (movingLeftArrow2_Y != 0 && (((pixel_row >= (movingLeftArrow2_Y - arrowWidth/2)) &&
             (pixel_row <= (movingLeftArrow2_Y + arrowWidth/2)) &&
             (pixel_col >= leftArrow_X) &&
             (pixel_col <= (leftArrow_X + arrowHeight))
           )||(
             (pixel_col >= (leftArrow_X - arrowHeight)) &&
             (pixel_col <= leftArrow_X) &&
             (pixel_row >= (movingLeftArrow2_Y - (pixel_col - leftArrow_X + arrowHeight))) &&
             (pixel_row <= (movingLeftArrow2_Y + (pixel_col - leftArrow_X + arrowHeight))))))) begin
            movingLeftArrow_on = 1'b1;
        end
        else begin
            movingLeftArrow_on = 1'b0;
        end
        
        if ((movingDownArrow_Y != 0 && (((pixel_col >= (downArrow_X - arrowWidth/2)) &&
             (pixel_col <= (downArrow_X + arrowWidth/2)) &&
             (pixel_row >= (movingDownArrow_Y - arrowHeight)) &&
             (pixel_row <= movingDownArrow_Y)
           )||(
             (pixel_row >=  movingDownArrow_Y) &&
             (pixel_row <= (movingDownArrow_Y + arrowHeight)) &&
             (pixel_col >= (downArrow_X - (movingDownArrow_Y + arrowHeight - pixel_row))) &&
             (pixel_col <= (downArrow_X + (movingDownArrow_Y + arrowHeight - pixel_row)))))) ||
            (movingDownArrow2_Y != 0 && (((pixel_col >= (downArrow_X - arrowWidth/2)) &&
             (pixel_col <= (downArrow_X + arrowWidth/2)) &&
             (pixel_row >= (movingDownArrow2_Y - arrowHeight)) &&
             (pixel_row <= movingDownArrow2_Y)
           )||(
             (pixel_row >=  movingDownArrow2_Y) &&
             (pixel_row <= (movingDownArrow2_Y + arrowHeight)) &&
             (pixel_col >= (downArrow_X - (movingDownArrow2_Y + arrowHeight - pixel_row))) &&
             (pixel_col <= (downArrow_X + (movingDownArrow2_Y + arrowHeight - pixel_row))))))) begin
            movingDownArrow_on = 1'b1;
        end
        else begin
            movingDownArrow_on = 1'b0;
        end
        
        if ((movingUpArrow_Y != 0 && (((pixel_col >= (upArrow_X - arrowWidth/2)) &&
             (pixel_col <= (upArrow_X + arrowWidth/2)) &&
             (pixel_row >= movingUpArrow_Y) &&
             (pixel_row <= (movingUpArrow_Y + arrowHeight))
           )||(
             (pixel_row >= (movingUpArrow_Y - arrowHeight)) &&
             (pixel_row <= movingUpArrow_Y) &&
             (pixel_col >= (upArrow_X - (pixel_row - movingUpArrow_Y + arrowHeight))) &&
             (pixel_col <= (upArrow_X + (pixel_row - movingUpArrow_Y + arrowHeight)))))) ||
            (movingUpArrow2_Y != 0 && (((pixel_col >= (upArrow_X - arrowWidth/2)) &&
             (pixel_col <= (upArrow_X + arrowWidth/2)) &&
             (pixel_row >= movingUpArrow2_Y) &&
             (pixel_row <= (movingUpArrow2_Y + arrowHeight))
           )||(
             (pixel_row >= (movingUpArrow2_Y - arrowHeight)) &&
             (pixel_row <= movingUpArrow2_Y) &&
             (pixel_col >= (upArrow_X - (pixel_row - movingUpArrow2_Y + arrowHeight))) &&
             (pixel_col <= (upArrow_X + (pixel_row - movingUpArrow2_Y + arrowHeight))))))) begin
            movingUpArrow_on = 1'b1;
        end
        else begin
            movingUpArrow_on = 1'b0;
        end
    
        if ((movingRightArrow_Y != 0 && (((pixel_row >= (movingRightArrow_Y - arrowWidth/2)) &&
             (pixel_row <= (movingRightArrow_Y + arrowWidth/2)) &&
             (pixel_col >= (rightArrow_X - arrowHeight)) &&
             (pixel_col <= rightArrow_X)
           )||(
             (pixel_col >= rightArrow_X) &&
             (pixel_col <= (rightArrow_X + arrowHeight)) &&
             (pixel_row >= (movingRightArrow_Y - (rightArrow_X + arrowHeight - pixel_col))) &&
             (pixel_row <= (movingRightArrow_Y + (rightArrow_X + arrowHeight - pixel_col)))))) ||
            (movingRightArrow2_Y != 0 && (((pixel_row >= (movingRightArrow2_Y - arrowWidth/2)) &&
             (pixel_row <= (movingRightArrow2_Y + arrowWidth/2)) &&
             (pixel_col >= (rightArrow_X - arrowHeight)) &&
             (pixel_col <= rightArrow_X)
           )||(
             (pixel_col >= rightArrow_X) &&
             (pixel_col <= (rightArrow_X + arrowHeight)) &&
             (pixel_row >= (movingRightArrow2_Y - (rightArrow_X + arrowHeight - pixel_col))) &&
             (pixel_row <= (movingRightArrow2_Y + (rightArrow_X + arrowHeight - pixel_col))))))) begin
            movingRightArrow_on = 1'b1;
        end
        else begin
            movingRightArrow_on = 1'b0;
        end
    end   

    //------------------------------------------------------------------

    //------------------------------------------------------------------
    // process to move all moving arrows once every frame
    // (i.e., once every vsync pulse)
    //------------------------------------------------------------------
    
    always_ff @(posedge v_sync) begin : movingArrows
        // Check if game is idle and off / start button just pressed OR game is on and running / sets remain / all four arrow timers are 0
        if ((!gameOn && game_idle_state && startGame && !btn_prev[0]) ||
            (gameOn && game_running && endGame > 0 &&
             leftArrowTimer == 0 && rightArrowTimer == 0 &&
             upArrowTimer == 0 && downArrowTimer == 0)) begin
            // Reset endGame / hit_count / rnd to defaults while turning gameOn => 1
            if (!gameOn) begin
                gameOn <= 1'b1;
                endGame <= 9;
                hit_count <= 8'd0;
                rnd = 0;
            end else begin
                // If game is active but not completed reset rnd and endGame
                rnd = 10 - endGame;
                endGame <= endGame - 1;
            end
            // Uses rnd to cycle through sequence array
            leftArrowTimer  <= timerArray[rnd][0];
            rightArrowTimer <= timerArray[rnd][1];
            upArrowTimer    <= timerArray[rnd][2];
            downArrowTimer  <= timerArray[rnd][3];
        end

        if (game_running) begin
            // If moving arrows come above the hit line, move them to the top of the screen
            //---------------------------------------------------------
            if (movingLeftArrow_Y >= (staticArrow_Y - arrowWidth / 2))
                movingLeftArrow_Y <= movingLeftArrow_Y - 11'd3;
            else
                movingLeftArrow_Y <= 11'd0;
            if (movingLeftArrow2_Y >= (staticArrow_Y - arrowWidth / 2))
                movingLeftArrow2_Y <= movingLeftArrow2_Y - 11'd3;
            else
                movingLeftArrow2_Y <= 11'd0;
            if (movingRightArrow_Y >= (staticArrow_Y - arrowWidth / 2))
                movingRightArrow_Y <= movingRightArrow_Y - 11'd3;
            else
                movingRightArrow_Y <= 11'd0;
            if (movingRightArrow2_Y >= (staticArrow_Y - arrowWidth / 2))
                movingRightArrow2_Y <= movingRightArrow2_Y - 11'd3;
            else
                movingRightArrow2_Y <= 11'd0;
            if (movingUpArrow_Y >= (staticArrow_Y - arrowWidth / 2))
                movingUpArrow_Y <= movingUpArrow_Y - 11'd3;
            else
                movingUpArrow_Y <= 11'd0;
            if (movingUpArrow2_Y >= (staticArrow_Y - arrowWidth / 2))
                movingUpArrow2_Y <= movingUpArrow2_Y - 11'd3;
            else
                movingUpArrow2_Y <= 11'd0;
            if (movingDownArrow_Y >= (staticArrow_Y - arrowWidth / 2))
                movingDownArrow_Y <= movingDownArrow_Y - 11'd3;
            else
                movingDownArrow_Y <= 11'd0;
            if (movingDownArrow2_Y >= (staticArrow_Y - arrowWidth / 2))
                movingDownArrow2_Y <= movingDownArrow2_Y - 11'd3;
            else
                movingDownArrow2_Y <= 11'd0;
            // -------------------------------------------------------

            // Arrow timer resetting logic----------------------------
            // Decrements timer by 1 for every cycle timer is greater than 1
            if(leftArrowTimer > 11'd1) begin
                leftArrowTimer <= leftArrowTimer - 11'd1;
                // Check if timer is ready to finish 
            end else if(leftArrowTimer == 11'd1) begin
                // Move arrow and deactivate timer
                if (movingLeftArrow_Y == 0 &&
                    movingLeftArrow2_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if moving arrow1 has completed its cycle and arrow 2 is active before reseting arrow 1 timer
                    movingLeftArrow_Y <= 11'd550;
                    leftArrowTimer <= 11'd0;
                end else if (movingLeftArrow2_Y == 0 &&
                             movingLeftArrow_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if arrow2 has finished its cycle before resetting arrow 1 timer
                    movingLeftArrow2_Y <= 11'd550;
                    leftArrowTimer <= 11'd0;
                end
            end
        
        // Check if timer is active or not
            if(upArrowTimer > 11'd1) begin
                upArrowTimer <= upArrowTimer - 11'd1;
                // Check if timer is ready to finish
            end else if(upArrowTimer == 11'd1) begin
                // Move arrow and deactivate timer
                if (movingUpArrow_Y == 0 &&
                    movingUpArrow2_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if moving arrow1 has completed its cycle and arrow 2 is active before reseting arrow 1 timer
                    movingUpArrow_Y <= 11'd550;
                    upArrowTimer <= 11'd0;
                end else if (movingUpArrow2_Y == 0 &&
                             movingUpArrow_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if arrow2 has finished its cycle before resetting arrow 1 timer
                    movingUpArrow2_Y <= 11'd550;
                    upArrowTimer <= 11'd0;
                end
            end
        
        // Check if timer is active or not
            if(downArrowTimer > 11'd1) begin
                downArrowTimer <= downArrowTimer - 11'd1;
                // Check if timer is ready to finish
            end else if(downArrowTimer == 11'd1) begin
                // Move arrow and deactivate timer
                if (movingDownArrow_Y == 0 &&
                    movingDownArrow2_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if moving arrow1 has completed its cycle and arrow 2 is active before reseting arrow 1 timer
                    movingDownArrow_Y <= 11'd550;
                    downArrowTimer <= 11'd0;
                end else if (movingDownArrow2_Y == 0 &&
                             movingDownArrow_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if arrow2 has finished its cycle before resetting arrow 1 timer
                    movingDownArrow2_Y <= 11'd550;
                    downArrowTimer <= 11'd0;
                end
            end
        
            if(rightArrowTimer > 11'd1) begin
                rightArrowTimer <= rightArrowTimer - 11'd1;
                // Check if timer is ready to finish
            end else if(rightArrowTimer == 11'd1) begin
                // Move arrow and deactivate timer
                if (movingRightArrow_Y == 0 &&
                    movingRightArrow2_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if moving arrow1 has completed its cycle and arrow 2 is active before reseting arrow 1 timer
                    movingRightArrow_Y <= 11'd550;
                    rightArrowTimer <= 11'd0;
                end else if (movingRightArrow2_Y == 0 &&
                             movingRightArrow_Y < (11'd550 - 2 * arrowHeight)) begin
                    //Checks if arrow2 has finished its cycle before resetting arrow 1 timer
                    movingRightArrow2_Y <= 11'd550;
                    rightArrowTimer <= 11'd0;
                end
            end
            // ------------------------------------------------------------------

            // Hit detection logic-----------------------------------------------
            // On button press && in hit detection range move arrow to the top of the screen
            if (leftPress && (movingLeftArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingLeftArrow_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingLeftArrow_Y <= 11'd0;
            else if (leftPress && (movingLeftArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingLeftArrow2_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingLeftArrow2_Y <= 11'd0;
            if (rightPress && (movingRightArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingRightArrow_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingRightArrow_Y <= 11'd0;
            else if (rightPress && (movingRightArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingRightArrow2_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingRightArrow2_Y <= 11'd0;
            if (upPress && (movingUpArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingUpArrow_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingUpArrow_Y <= 11'd0;
            else if (upPress && (movingUpArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingUpArrow2_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingUpArrow2_Y <= 11'd0;
            if (downPress && (movingDownArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingDownArrow_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingDownArrow_Y <= 11'd0;
            else if (downPress && (movingDownArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                movingDownArrow2_Y <= (staticArrow_Y + arrowWidth / 2)))
                movingDownArrow2_Y <= 11'd0;
            // ------------------------------------------------------------------ 

            // Check if lane button is pressed / either arrow is in the hit window / add 1 for each lane that registers a hit
            hit_count <= hit_count
                + 8'(leftPress && ((movingLeftArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingLeftArrow_Y <= (staticArrow_Y + arrowWidth / 2)) || (movingLeftArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingLeftArrow2_Y <= (staticArrow_Y + arrowWidth / 2))))
                + 8'(rightPress && ((movingRightArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingRightArrow_Y <= (staticArrow_Y + arrowWidth / 2)) || (movingRightArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingRightArrow2_Y <= (staticArrow_Y + arrowWidth / 2))))
                + 8'(upPress && ((movingUpArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingUpArrow_Y <= (staticArrow_Y + arrowWidth / 2)) || (movingUpArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingUpArrow2_Y <= (staticArrow_Y + arrowWidth / 2))))
                + 8'(downPress && ((movingDownArrow_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingDownArrow_Y <= (staticArrow_Y + arrowWidth / 2)) || (movingDownArrow2_Y >= (staticArrow_Y - arrowWidth / 2) &&
                    movingDownArrow2_Y <= (staticArrow_Y + arrowWidth / 2))));

            // Finish after the final set has spawned and both slots in each lane are empty.
            if (gameOn && endGame == 0 &&
                leftArrowTimer == 0 && rightArrowTimer == 0 &&
                upArrowTimer == 0 && downArrowTimer == 0 &&
                movingLeftArrow_Y == 0 && movingLeftArrow2_Y == 0 &&
                movingRightArrow_Y == 0 && movingRightArrow2_Y == 0 &&
                movingUpArrow_Y == 0 && movingUpArrow2_Y == 0 &&
                movingDownArrow_Y == 0 && movingDownArrow2_Y == 0)
                gameOn <= 1'b0;
        end
    end

    // from I-Gringeri/FinalProjectCPE487 Attempt_1/song_controller.vhd lines 54-65 and 118
    always_ff @(posedge v_sync) begin : gameState
        if (startGame && !btn_prev[0]) begin
            case (current_state)
                STATE_IDLE: current_state <= STATE_PLAYING;
            endcase
        end
        if (selectButton && !btn_prev[1]) begin
            case (current_state)
                STATE_PLAYING: current_state <= STATE_PAUSED;
                STATE_PAUSED:  current_state <= STATE_PLAYING;
            endcase
        end
        if (game_running && endGame == 0 && !gameOn) begin
            current_state <= STATE_IDLE;
        end
        btn_prev <= {selectButton, startGame};
    end

    //------------------------------------------------------------------
    // Start screen: DDR graphic, 600x600, centered on 800x600
    //------------------------------------------------------------------

    ddr_display start_screen (
        .pixel_row (pixel_row),
        .pixel_col (pixel_col),
        .icon_x    (11'd100),
        .icon_y    (11'd0),
        .red       (ddr_r),
        .green     (ddr_g),
        .blue      (ddr_b),
        .visible   (ddr_vis)
    );

    //------------------------------------------------------------------
    // Start screen text under the image: "PRESS BTNC TO START"
    //------------------------------------------------------------------

    start_text start_msg (
        .pixel_row (pixel_row),
        .pixel_col (pixel_col),
        .text_on   (start_text_on),
        .banner_on (start_banner_on)
    );

    //------------------------------------------------------------------
    // Pause screen text: "PAUSED"
    //------------------------------------------------------------------

    pause_screen pause_msg (
        .pixel_row  (pixel_row),
        .pixel_col  (pixel_col),
        .letters_on (pause_letters_on)
    );

    // from matthewjcho/doodle_jump doodle_jump.vhd lines 446-461, screen colors from welcome_screen.vhd and pause_screen.vhd lines 24-29
    always_comb begin : ColorSelect
        if (game_idle_state) begin
            // start screen: white text on a black box, then DDR graphic on black
            if (start_text_on) begin
                red   = 4'hF;
                green = 4'hF;
                blue  = 4'hF;
            end
            else if (start_banner_on) begin
                red   = 4'h0;
                green = 4'h0;
                blue  = 4'h0;
            end
            else if (ddr_vis) begin
                red   = ddr_r;
                green = ddr_g;
                blue  = ddr_b;
            end
            else begin
                red   = 4'h0;
                green = 4'h0;
                blue  = 4'h0;
            end
        end
        else if (game_pause_state) begin
            // pause screen: blue "PAUSED" on black
            if (pause_letters_on) begin
                red   = 4'h0;
                green = 4'h7;
                blue  = 4'hD;
            end
            else begin
                red   = 4'h0;
                green = 4'h0;
                blue  = 4'h0;
            end
        end
        else begin
            red   = {4{S_red}};
            green = {4{S_green}};
            blue  = {4{S_blue}};
        end
    end
    
endmodule
