#include <Arduino.h>
#include <EEPROM.h>
#include <USBHost_t36.h>

// Teensy pins 2, 3, 4, 5 go to Nexys JA1, JA2, JA3, JA4.
// Select Teensy 4.1 and USB Type: Serial in Arduino IDE.
// First use: open Serial Monitor, release all arrows, and send n.
// Hold each arrow alone while sending its letter: u, d, l, r.
// The four bindings are saved when all four have been learned.

USBHost usbHost;
USBHIDParser hidParser(usbHost);
JoystickController dancePad(usbHost);

constexpr uint8_t outputPins[] = {2, 3, 4, 5};
constexpr char directionKeys[] = "udlr";
constexpr uint8_t directionCount = 4;
constexpr uint8_t axisCount = 64;
constexpr uint32_t mapSignature = 0x44504131;

enum BindingType : uint8_t { Unmapped, Button, Axis };

struct Binding {
    uint8_t type;
    uint8_t index;
    int32_t pressedValue;
};

struct PadMap {
    uint32_t signature;
    uint16_t vendorId;
    uint16_t productId;
    Binding directions[directionCount];
};

PadMap padMap{};
uint32_t buttons = 0;
uint32_t neutralButtons = 0;
uint64_t reportedAxes = 0;
int32_t axes[axisCount]{};
int32_t neutralAxes[axisCount]{};
bool connected = false;
bool haveReport = false;
bool learning = false;
bool mapReady = false;

bool mapIsValid() {
    if (padMap.signature != mapSignature) {
        return false;
    }
    for (const Binding &binding : padMap.directions) {
        if (!((binding.type == Button && binding.index < 32) ||
              (binding.type == Axis && binding.index < axisCount))) {
            return false;
        }
    }
    return true;
}

bool isPressed(const Binding &binding);
bool isPressed(const Binding &binding) {
    if (binding.type == Button) {
        return ((buttons >> binding.index) & 1u) == uint32_t(binding.pressedValue);
    }
    return (reportedAxes & (uint64_t(1) << binding.index)) &&
           axes[binding.index] == binding.pressedValue;
}

void updateOutputs() {
    for (uint8_t i = 0; i < directionCount; ++i) {
        const bool pressed = connected && haveReport && mapReady &&
                             isPressed(padMap.directions[i]);
        digitalWrite(outputPins[i], pressed ? HIGH : LOW);
    }
}

void learnDirection(uint8_t direction) {
    const uint32_t changedButtons = buttons ^ neutralButtons;
    Binding binding{};
    if (changedButtons && !(changedButtons & (changedButtons - 1))) {
        const uint8_t bit = __builtin_ctz(changedButtons);
        binding = {Button, bit, int32_t((buttons >> bit) & 1u)};
    } else if (!changedButtons) {
        for (uint8_t axis = 0; axis < axisCount; ++axis) {
            if ((reportedAxes & (uint64_t(1) << axis)) && axes[axis] != neutralAxes[axis]) {
                if (binding.type != Unmapped) {
                    Serial.println("More than one axis changed. Release and try again.");
                    return;
                }
                binding = {Axis, axis, axes[axis]};
            }
        }
    }

    if (binding.type == Unmapped) {
        Serial.println("No single button or axis change. Hold only that arrow and resend.");
        return;
    }

    for (uint8_t i = 0; i < directionCount; ++i) {
        const Binding &other = padMap.directions[i];
        if (i != direction && other.type == binding.type &&
            other.index == binding.index && other.pressedValue == binding.pressedValue) {
            Serial.println("That input is already assigned. Check which arrow you are holding.");
            return;
        }
    }

    padMap.directions[direction] = binding;
    Serial.printf("Learned %c: %s %u, value %ld\n", directionKeys[direction],
                  binding.type == Button ? "button bit" : "axis",
                  unsigned(binding.index), long(binding.pressedValue));

    if (mapIsValid()) {
        EEPROM.put(0, padMap);
        learning = false;
        mapReady = true;
        Serial.println("Saved. All four outputs are enabled. Send n to recalibrate.");
        updateOutputs();
    }
}

void setup() {
    for (uint8_t pin : outputPins) {
        pinMode(pin, OUTPUT);
        digitalWrite(pin, LOW);
    }
    Serial.begin(115200);
    EEPROM.get(0, padMap);
    usbHost.begin();
}

void loop() {
    usbHost.Task();

    const bool padPresent = bool(dancePad);
    if (padPresent != connected) {
        connected = padPresent;
        haveReport = false;
        learning = false;
        reportedAxes = 0;
        mapReady = connected && mapIsValid() &&
                   padMap.vendorId == dancePad.idVendor() &&
                   padMap.productId == dancePad.idProduct();
        updateOutputs();
        if (connected) {
            Serial.println(mapReady ? "Dance pad connected. Saved mapping loaded."
                                    : "Dance pad connected. Release all arrows and send n.");
        }
    }

    if (connected && dancePad.available()) {
        buttons = dancePad.getButtons();
        reportedAxes = dancePad.axisMask();
        for (uint8_t i = 0; i < axisCount; ++i) {
            if (reportedAxes & (uint64_t(1) << i)) {
                axes[i] = dancePad.getAxis(i);
            }
        }
        dancePad.joystickDataClear();
        haveReport = true;
        updateOutputs();
    }

    const int command = Serial.read();
    if (command == 'n') {
        if (!haveReport) {
            Serial.println("No pad report yet. Tap and release an arrow, then send n again.");
            return;
        }
        neutralButtons = buttons;
        for (uint8_t i = 0; i < axisCount; ++i) {
            neutralAxes[i] = axes[i];
        }
        padMap = {};
        padMap.signature = mapSignature;
        padMap.vendorId = dancePad.idVendor();
        padMap.productId = dancePad.idProduct();
        learning = true;
        mapReady = false;
        updateOutputs();
        Serial.println("Neutral captured. Hold each arrow alone and send u, d, l, or r.");
    } else if (learning && command >= 0) {
        for (uint8_t i = 0; i < directionCount; ++i) {
            if (command == directionKeys[i]) {
                learnDirection(i);
                break;
            }
        }
    }
}
