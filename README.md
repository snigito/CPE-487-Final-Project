# CPE-487-Final-Project
By Sean Nigito, Evan Espinoza, Daniel Balabanov

We pledge our honor that we have abided by the Stevens honor system

## Overview
For our final project our group decided to make a Dance Dance Revolution (DDR) inspired rhythm game using the Nexus A7-100T FPGA board. Players use the accompanying dance pad controller to interface with the game.

A Teensy 4.1 microcontroller is used to interpret inputs from the dance pad and translate them to the FPGA. The FPGA handles all game logic and scoring mechanics.


## How to run the project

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

### 2. Hardware Setup and Wiring

#### Connecting the USB Breakout Board to the Teensy

**Be Careful when soldering! The board components are delicate and easily broken!**

Solder male pins or jumper wires to the Teensy on 4 pins of the USB host section. Pins: GND, D+, D-, 5V

Wire the Teensy to the breakout board using this guide.

| Teensy 4.1 | USB Breakout Pin |
|------------------|-----------------------|
| `5V` | `VBUS` |
| `D-` | `D-` |
| `D+` | `D+` |
| `GND` | `GND` |

Next use jumper wires to connect to the Teensy to the FPGA on the pins below.

| Teensy 4.1 | FPGA |
|------------------|-----------------------|
| `2` | `JA1` |
| `3` | `JA2` |
| `4` | `JA3` |
| `5` | `JA4` |
| `G` | `GND` |

<p align="center">
  <img src="images/hardware.jpeg" width="600">
  <br>
  <em>Complete hardware circuit</em>
</p>

### 3. Software Setup
Download and install Vivado and Arduino IDE on a computer running windows. Clone the repository in a folder of your choosing. Open the DancePadBridge.ino file using Arduino IDE. Go into File -> Preferences -> additional board manager URLs and paste the following url:

> https://www.pjrc.com/teensy/package_teensy_index.json

This will allow you to select the Teensy 4.1 as a board in Arduino IDE. Plug the dance pad into the USB breakout board. Then plug the computer into the Teensy using a USB A to micro USB cable. Upload the file to the Teensy and press the small white button on the board to turn it on. 

### Dance Pad Calibration

Calibration is required on the first use of the Teensy. Once completed, the input mappings are stored and retained
between power cycles.

1. Connect the dance pad to the USB breakout board.
2. Open the Serial Monitor in the Arduino IDE.
3. Set the baud rate to 115200.
4. Follow the calibration sequence below, sending each command
   through the Serial Monitor.

| Dance Pad Input | Serial Command |
|-----------------|----------------|
| Release all arrows | `n` |
| Hold Up | `u` |
| Hold Down | `d` |
| Hold Left | `l` |
| Hold Right | `r` |

Release each arrow before pressing the next one.

Once calibration is complete, the following message should appear:

> Saved. All four outputs are enabled. Send n to recalibrate.

The dance pad is now ready for use. Calibration can be repeated
at any time by sending `n` with all arrows released.

For the last step plug the FPGA into the computer and open the Vivado project. Click the generate bitstream button on the left menu. **This step can take some time!** 

Once the bitstream generation is complete then turn on the FPGA. On the left menu in Vivado open the Hardware Manager and select auto connect to connect the FPGA. Then select upload bitstream and upload the file. 

Finally use the VGA to HDMI adaptor to connect the FPGA to the TV and complete the setup!

## Running the game
The game will open to a start screen with a image of the dance pad. Press the middle button `BTNC` to start the game. 

The game will run a sequence of 40 arrows which will come in a random order each time. Once the sequence is over the game will finish and return to the start screen.

While the sequence is running the game can be paused by pressing `BTNU`. This will display a pause screen where the player can resume their game by pressing `BTNU` again. 

When an arrow reaches one of the static score zones press the cooresponding arrow/s with your feet to score a point. 

Your current points will be displayed on the 8 figure display built into the FPGA. This number will persist when the game finishes so you can see how you did before starting another round. 

**Have fun!**

<p align="center">
  <img src="images/gameplay.jpg" width="600">
  <br>
  <em>Arrows moving up towards scorce zones during gameplay</em>
</p>

## Internal System Logic Diagrams
<p align="center">
  <img src="images/gamelogicfsm.png" width="400">
  <img src="images/gamestatefsm.png" width="400">
</p>

## Project Road Map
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

## Modified Coding Sections

### `pong.sv`

#### Initializations
- 5 button inputs from the board's D-Pad for development testing (Lines 10–14)
- JA is used for dance pad integration (Line 16)
- S_hits used to receive score from arrows.sv (Line 36)
- display variable used to store decimal score digits (Line 38)

#### Modifications
- Original functionality from Lab 6 (Pong)
- Conversion for binary S_hits -> decimal display variable (Lines 66–69)
- Added port mapping for the arrows module for select/start/JA/Score (Lines 78–87)
- Added port mapping for display variable in leddec16 module (Line 127)

### `arrows.sv`

#### Initializations
- Input variables for all button presses (Lines 6–11)
- Output variable hit_count -> pong.sv (Line 17)
- Status variables for turning on all arrows (Lines 24–32)
- X-position variables of all arrows (Lines 34–38)
- Y-position variables of all arrows (Lines 40–53)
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

`ddr_display.sv` shows the dance pad graphic on the start screen. The image is in the file as a 300x300 grid of 4-bit color numbers. For every pixel, the module takes `pixel_row` and `pixel_col`, it divides the offset from the top-left corner by 2 to find the matching spot in the grid (Lines 338–382). A second `case` turns the number into 4-bit `red`, `green` and `blue` values from a 15-color palette (Lines 362–379). Each grid pixel covers a 2x2 block on screen, so the graphic fills 600x600 pixels, and `arrows.sv` places the corner at (100, 0) to center the graphic on the 800x600 display. This sprite format comes from `burger.vhd` in the [Overcooked](https://github.com/kata011605-glitch/Overcooked) project by Kaitlyn Adams, Malia Chopra and Zihan Sun, which stores a 32x32 burger the same way. We scaled the idea up from 32x32 with 7 colors to 300x300 with 15 colors.

### `start_text.sv`

- Creation of the "PRESS BTNC TO START" text
- Text positioning and character drawing
- Text and banner visibility
- Integration into the idle game state

`start_text.sv` makes the "PRESS BTNC TO START" under the dance pad image. The message is one string (Lines 30–31). The letter style comes from `welcome_screen.vhd` in the [Doodle Jump](https://github.com/matthewjcho/doodle_jump) project by Matthew Cho, Michael Pearson and Tuan Duc Chu, which builds its letters from 4x4 squares with one pixel-range check per square. We kept their letter size and spacing but replaced the hand-written checks with the font table and message string. `banner_on`, marks a black box behind the text so the graphic does not show through. While the game sits in the idle state, `ColorSelect` in `arrows.sv` draws the text white, the box black, and the graphic everywhere else (Lines 548–571). 

<p align="center">
  <img src="images/start_screen.png" width="500">
  <br>
  <em>Start screen</em>
</p>

### `pause_screen.sv`

- Creation of the "PAUSED" text
- Text positioning and character drawing
- Text visibility
- Integration into the paused game state

`pause_screen.sv` shows "PAUSED" when the player presses `BTNU` during the game. Each letter is a set of rectangles placed around a center point of (400, 300), 80 pixels tall with 5-pixel-wide strokes (Lines 18–19, 23–92). When `game_pause_state` is high, `ColorSelect` in `arrows.sv` draws those pixels in the same blue as the dance pad graphic on a black background (Lines 572–584). Arrow movement, timers and hit detection all stop while paused, and a second `BTNU` press resumes the game from the same spot. This file is a SystemVerilog port of `pause_screen.vhd` from the [Doodle Jump](https://github.com/matthewjcho/doodle_jump) project. We kept their letter shapes and placement, and moved the pause-state check and color choice into `arrows.sv`. 

<p align="center">
  <img src="images/pause_screen.png" width="500">
  <br>
  <em>Pause screen</em>
</p>

## Conclusion

### Responsibilities

Throughout this project, we have been able to use lab 6 as a base to create our DDR game. We have gained a deeper understanding of systemVerilog and its systems and use cases. Here are the main contributions from each team member:

- Sean created the github repo and taught us how to use it efficiently. He ordered the dance pad, ordered its components, and created the .ino file that allows it to communicate inputs to our FPGA board. He created the timer logic used in our system, logic that makes arrows disappear after being hit, and general debugging/testing throughout development. 
- Evan created the logic for drawing arrows, displayed the score counter on the FPGA, and overall game logic that checks if the game is running so that multiple arrows would not run sequences at the same time. He also worked on port mapping for buttons, creating complex sequences for the arrows, and general debugging/testing of all signals and their connections.
- Dan was responsible for creating the pause screen and the start screen along with their logic variables to check when the game is running or not. He worked on the bit maps for the images and text used on the pause and start screen. He worked on integrating the start and pause screen modules into the arrows module and debugging/testing the functionality of the screens with the rest of the program.

### Timeline

- November 19th – 24th: Repository creation, project planning, initial roadmap, and importing the Lab 6 Pong starter code.
- November 24th – December 2nd: Creating static and moving squares, shaping them into directional arrows, and establishing the hit line.
- December 3rd – 4th: Developing the initial game logic and basic arrow sequences.
- December 8th: Implementing hit detection, score display, and score reset functionality.
- December 8th – 10th: Developing the start and pause screens and integrating game state logic.
- December 10th: Implementing complex arrow sequences, multiple arrows per lane, endgame functionality, and dance pad integration.
- December 11th – 15th: Finalizing game logic, debugging, indentation, and code annotation.
- December 18th: Completing GitHub documentation, FSM diagrams, and hardware setup instructions.

### Challenges

We faced a few challenges in the creation of our game. Trying to draw the arrows using VGA pixel coordinates took us a while to implement into the code due to the sloped nature of the arrow shape. We solved this by separating the arrow and body into two different entities in the same OR statement for the drawing logic. Once we had it down though, we created two more sets of arrows that would be toggled on and off near the bottom of the screen for the moving arrows.

The next challenge after getting the arrows to slide up the screen was hit detection. We used a position based hit-detection method. If the arrows are within the range, the buttons will allow for an increment in the score during the corresponding button press. Next we had to make sure the score is incremented during actual gameplay sections of our game and that the score is reset when starting a new game and not carrying it over when it does not have to.

Another problem creating the complex sequence that works with our game logic. We implemented our main game logic using a timer-based system. Every arrow has its own timer that is constantly being checked. As they run down from their values assigned in the sequence timer matrix, the timers will reset each arrow to its default position. We had issues with the separate arrows firing sequences at the same time making the arrow spawning look erratic. We solved this by adding checks that make sure the arrow 1 will not start its sequence once all of arrow 2's timers have reached 0. 

The next part was figuring out where and when to increment score and check different logic variables throughout our game states. The way we did this was by making sure that to start the game, gameOn, game_running, and endGame checks were active during the start button press. This ensures that we checked all logic variables once we press the start button that make the game function in the background. 

Lastly, once the button is pressed, we will have our rnd variable reset and start to pass through sequences while the game is still active. If the game is not active and the start button is used, it will reset the score, endGame counter, rnd, and turn gameOn to 1. Only after all of these checks, can the dance pad buttons be used to increment the score counter. Once 10 sequences are exhausted, the arrows will stop spawning from the bottom of the screen so that the player can check their score and decide to play another game. The main difficulties was trying to figure out where to reset each game status check within our code to make sure different parts of the sequence would not disturb things like the score or the status screens.


### Future Improvements

- Synchronizing arrow sequences with music.
- Adding multiple difficulty levels.
- Improving visual effects and feedback for successful hits.
- Adding a high score system.

### Code References and Credits

- Lab 6 Pong starter code
- External code and references
- GenAI Assistance
