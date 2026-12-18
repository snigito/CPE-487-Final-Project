# CPE-487-Final-Project
By Sean Nigito, Evan Espinoza, Daniel Balabanov

"We pledge our honor that we have abided by the Stevens honor system"

### 1. Required Materials

#### Hardware

- Nexys A7-100T FPGA Board
- Teensy 4.1 Microcontroller
- USB-A Breakout Board
- USB Dance Pad
- VGA to HDMI Adapter
- HDMI Cable
- Micro-USB Cable
- Jumper Wires
- Monitor or TV with HDMI Input
- Jumper wires

#### Software

- AMD Vivado
- Arduino IDE
- Teensy Board Support Package

#### Required Tools
- Soldering Iron
- Solder
- Wire Strippers

#### Hardware Purchase Links

The following are links to the specific components used in our project which were not provided as standard for the class.

| Component | Link |
|-----------|------|
| Teensy 4.1 | [Purchase Link](https://www.amazon.com/dp/B08CTM3279?ref=ppx_yo2ov_dt_b_fed_asin_title) |
| USB-A Breakout Board | [Purchase Link](https://www.amazon.com/dp/B0B1F46LTN?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1) |
| Dance Pad | [Purchase Link](https://www.amazon.com/dp/B0FK3V82DL?ref=ppx_yo2ov_dt_b_fed_asin_title) |

<p align="center">
  <img src="images/teensy.jpg" width="200">
  <img src="images/usbBreakout.jpg" width="200">
  <img src="images/dancePad.jpeg" width="200">
</p>

## How to run the project

### 2. Vivado Setup

1. Clone or download the GitHub repository.
2. Open Vivado and create a new RTL project.
3. Select the Nexys A7-100T board.
4. Add the provided SystemVerilog source files.
5. Add the provided `.xdc` constraints file.
6. Configure the Clocking Wizard to generate the required VGA pixel clock.
7. Set `pong.sv` as the top-level module.
8. Run Synthesis and Implementation.
9. Generate the bitstream.

### 3. Hardware Setup and Programming

1. Upload the provided Arduino code to the Teensy 4.1.
2. Connect the USB dance pad to the Teensy through the USB-A breakout board.
3. Connect the Teensy outputs to the Nexys JA1–JA4 pins with a common ground.
4. Connect the Nexys VGA output to the monitor using the VGA-to-HDMI adapter.
5. Connect the Nexys board to the computer via USB and power it on.
6. Open Hardware Manager in Vivado and select Open Target → Auto Connect.
7. Program the Nexys A7 with the generated bitstream.
8. Press BTNC to start the game and BTNU to pause or resume.
9. Use the dance pad to register hits and view the score on the seven-segment display.

## Inputs/outputs

## Expected Behavior

- Display the start screen upon power-up.
- Press BTNC to start the game and reset the score.
- Colored arrows move upward across four directional lanes.
- Step on the corresponding dance pad direction within the hit window.
- Successful hits remove arrows and increment the decimal score.
- Up to two arrows per lane can appear without overlapping.
- Press BTNU to pause or resume the game.
- Return to the start screen after 10 sequences while retaining the final score.

## Internal System Logic Diagrams
<p align="center">
  <img src="images/gamelogicfsm.png" width="400">
  <img src="images/gamestatefsm.png" width="400">
</p>


## Modified Coding Sections

### `pong.sv`

#### Initializations
- 5 button inputs from the board's D-Pad for development testing (Lines 10–14)
- JA is used for dance pad integration (Line 16)
- S_hits used to receive score from arrows.sv (Line 35)
- display variable used to store decimal score digits (Line 37)

#### Modifications
- Original functionality from Lab 6 (Pong)
- Conversion for binary S_hits -> decimal display variable (Lines 66–69)
- Added port mapping for the arrows module for select/start/JA/Score (Lines 78–87)
- Added port mapping for display variable in leddec16 module (Line 128)

### `arrows.sv`

#### Initializations
- Input variables for all button presses (Lines 6–11)
- Output variable hit_count -> pong.sv (Line 17)
- Status variables for turning on all arrows (Lines 24–32)
- X position variables of all arrows (Lines 34–38)
- Y position variables of all arrows (Lines 40–53)
- Timer variables for all arrows (Lines 55–59)
- timerArray variable for storing set sequences (Lines 61–74)
- rnd variable to select sequence from array (Line 77)
- endGame variable to track remaining sequences (Line 80)
- gameOn logic variable checks for active game session (Line 83)
- Pause/Start screen logic variables (Lines 85–102)

#### Modifications
- Renamed module to arrows from batnball (Lab 6) (Line 1)
- ArrowDraw combinational logic block used to draw all arrows using the same method as the bat from Lab 6 (Lines 115–290)
- movingArrows sequential logic block updates arrow positions, spawn timers, sequence progression, and hit detection on each rising edge of v_sync (Lines 299–490)
- Added conditional logic to initialize the game and load subsequent arrow sequences (Lines 300–321)
- If game_running = 1, move arrows upward and reset their Y positions to 0 once they pass the hit window (Lines 323–357)
- Timer logic added to spawn either arrow1 or arrow2 when sufficient space is available within the lane (Lines 360–434)
- Hit detection logic is based on the Y-position of the current moving arrow (Lines 437–462)
- If the button is being pressed and the arrow is in the hit range, the score will increment (Lines 465–478)
- Game reset logic added after exhausting 10 sequences and clearing all remaining arrows (Lines 480–488)
- Game state logic added for starting, pausing, resuming, and returning to the start screen (Lines 493–509)

### `leddec16.sv`

- Original seven-segment decoder functionality from Lab 6 (Lines 29–48)
- Expansion from four digits to eight digits by increasing the data width and uncommenting digits 4–7 (Lines 3, 20–23, 63–66)
- Digit selection and display multiplexing (Lines 14–25, 57–69)
- Connection to the decimal hit count from `pong.sv` through the 32-bit data input (Line 3)

### `ddr_display.sv`

- Creation of the dance pad graphic
- Graphic positioning and pixel drawing
- RGB color and visibility outputs
- Integration into the start screen

### `start_text.sv`

- Creation of the "PRESS BTNC TO START" text
- Text positioning and character drawing
- Text and banner visibility
- Integration into the idle game state

### `pause_screen.sv`

- Creation of the "PAUSED" text
- Text positioning and character drawing
- Text visibility
- Integration into the paused game state

### Code References and Credits

- Lab 6 Pong starter code
- External code and references
- GenAI Assistance

## Road Map
This road map was used for group planning and organization.
| Goal | Description | 
| ---  |:----:       |
| Goal 1 | Create static score boxes |
| Goal 2 | Create moving boxes |
| Goal 3 | Shape boxes into arrows |
| Goal 4 | Make game on and basic sequence |
| Goal 5 | Make complex sequence with multi arrows |
| Goal 6 | Make hit detection for moving arrrows (buttons) |
| Goal 7 | response on static arrows for scoring |
| Goal 8 | score display on 8 figure display |
| Goal 9 | footpad integration |



## Conclusion
