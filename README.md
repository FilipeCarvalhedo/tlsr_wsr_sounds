# WTN6170 Sound Example for Telink TLSR8258

This project demonstrates how to use the WTN6170 sound chip with the Telink TLSR8258 microcontroller.

## Project Structure

```
testsound/
├── sdk/                    -> Telink_825X_SDK (included)
├── sound/
│   ├── sound_wtn6170.c     -> WTN6170 driver
│   └── sound_wtn6170.h     -> Driver header
├── tools/
│   └── telink_burn_tool/   -> USB flashing tool
├── app_config.h            -> Project configuration
├── main.c                  -> Usage example
├── makefile                -> Main makefile
├── project.mk              -> Object files configuration
├── install_deps.sh         -> Linux dependency installer
├── install_deps.bat        -> Windows dependency installer
└── README.md               -> This file
```

## Prerequisites

1. **TC32 Toolchain**: Compiler for Telink chips
   - Download: [Telink Wiki](http://wiki.telink-semi.cn/wiki/IDE-and-Tools/Burning-and-Debugging-Tools-for-all-Series/)

2. **Telink SDK**: Already included in `sdk/` folder

3. **Make**: Build tool

4. **Python + pyusb** (for flashing tools, Linux only)

## Quick Install

### Linux

```bash
chmod +x install_deps.sh
./install_deps.sh
```

### Windows

Right-click `install_deps.bat` and select "Run as administrator"

## Configuration

### 1. Configure GPIO pins (if needed)

Edit `sound/sound_wtn6170.h` to adjust pins for your board:

```c
// WTN6170 data pin
#define SOUND_PIN_DATA      GPIO_PB4

// WTN6170 busy pin
#define SOUND_PIN_BUSY      GPIO_PB5
```

### 2. Configure status LED (optional)

Edit `main.c` to adjust the LED pin:

```c
#define LED_PIN     GPIO_PC2
```

### 3. Select operation mode

Edit `main.c` to select the desired mode:

```c
#define MODE_DEMO_SOUNDS        0   // Play predefined sounds in loop
#define MODE_SCAN_SEQ           1   // Scan from 0 to end value
#define MODE_SINGLE_SOUND       2   // Play a single specific sound

// Select mode here:
#define SOUND_MODE              MODE_SINGLE_SOUND
```

## Building

```bash
cd testsound
make clean
make
```

Firmware will be generated at `out/testsound.bin`

## Flashing via USB (Linux)

The project includes a USB flashing tool in `tools/telink_burn_tool`.

### Prerequisites

```bash
pip install pyusb
```

### Available commands

```bash
# Show help
make help

# Compile and flash
make flash

# Erase all and flash
make flash_full

# Erase flash only
make erase

# Activate device
make activate

# Reset device
make reset

# Read flash to file
make read_flash
```

### USB Permissions (Linux)

If you have permission issues, create a udev rule:

```bash
sudo nano /etc/udev/rules.d/99-telink.rules
```

Add:
```
SUBSYSTEM=="usb", ATTR{idVendor}=="248a", MODE="0666"
```

Reload:
```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

## Hardware Connections

```
TLSR8258          WTN6170
---------         --------
PB4 (DATA)   -->  DATA
PB5 (BUSY)   -->  (optional)
GND          -->  GND
VCC (3.3V)   -->  VCC
```

**IMPORTANT**: WTN6170 typically operates at 3.3V. Check your module's datasheet.

## Available Sounds

| Enum                      | Description         |
|---------------------------|---------------------|
| SOUND_PLAY_WATER          | Water sound         |
| SOUND_PLAY_ERROR          | Error sound         |
| SOUND_PLAY_EMERGENCY      | Emergency sound     |
| SOUND_PLAY_NOTIFICATION   | Notification        |
| SOUND_PLAY_HIGH_BIP       | High beep           |
| SOUND_PLAY_RIGHT_PASSED   | Success/passed      |
| SOUND_PLAY_LOW_BATTERY    | Low battery         |

## API

```c
// Initialize sound module
uint32_t sound_init(void);

// Play a sound
uint32_t sound_play(sound_play_e play);

// Stop current sound
uint32_t sound_stop(void);

// Set volume (0-7)
uint32_t sound_volume(sound_volume_e volume);

// Send raw command (0-255)
uint32_t sound_send(uint8_t record);
```

## Usage Example

```c
#include "sound/sound_wtn6170.h"

void user_init(void)
{
    // Initialize
    sound_init();
    
    // Set volume
    sound_volume(SOUND_VOLUME_5);
}

void main_loop(void)
{
    // Play notification
    sound_play(SOUND_PLAY_NOTIFICATION);
    sleep_ms(1000);
    
    // Play beep
    sound_play(SOUND_PLAY_HIGH_BIP);
    sleep_ms(500);
}
```

## Troubleshooting

1. **"SDK not found" error**: Check if `sdk/` folder exists and contains the SDK
2. **Compilation error**: Make sure tc32-elf-gcc is in PATH
3. **No sound playing**: Check hardware connections and configured pins
4. **Volume too low**: Use `sound_volume(SOUND_VOLUME_7)` for maximum volume
5. **USB access denied (Linux)**: Set up udev rules or run with sudo

## License

This code is based on the original driver from the LoopKey project and the Telink Semiconductor SDK.
