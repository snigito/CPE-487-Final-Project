# CPE-487-Final-Project
By Sean Nigito, Evan Espinoza, Daniel Balabanov

We pledge our honor that we have abided by the Stevens honor system

## Overview
We made a DDR inspired rhythm game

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

### 2. Software Setup
Download and install Vivado and Arduino IDE on a computer running windows. Clone the repository in a folder of your choosing. Open the DancePadBridge.ino file using Ardunio IDE. Go into File -> Prefrences -> additional board manager URLs and paste the followiung url:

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

Once the bitstream generation is complete then turn on the FPGA. On the left menu in Viviado open the Hardware Manager and select auto connect to connect the FPGA. Then select upload bitstream and upload the file. 

Finally use the VGA to HDMI adaptor to connect the FPGA to the TV and complete the setup!

## Running the game
The game will open to a start screen with a image of the dance pad. Press the middle button `BTNC` to start the game. 

The game will run a secquence of 40 arrows which will come in a random order each time. Once the sequence is over the game will finish and return to the start screen.

While the sequence is running the game can be paused by pressing `BTNU`. This will display a pause screen where the player can resume their game by pressing `BTNU` again. 

When an arrow reaches one of the static score zones press the cooresponding arrow/s with your feet to score a point. 

Your current points will be displayed on the 8 figure display built into the FPGA. This number will persist when the game finishes so you can see how you did before starting another round. 

**Have fun!**



## Inputs/outputs


## Our Process/Modifications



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