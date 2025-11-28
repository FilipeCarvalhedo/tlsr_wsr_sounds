/**
 * @file     main.c
 * @brief    Simple example of WTN6170 driver usage
 *           For Telink TLSR8258 chip
 * 
 * This example initializes the sound module and plays different sounds
 * in sequence, demonstrating the basic driver functionalities.
 */

#include "tl_common.h"
#include "drivers.h"
#include "vendor/common/user_config.h"
#include "app_config.h"

#include "sound/sound_wtn6170.h"

//=============================================================================
// OPERATION MODES
//=============================================================================
#define MODE_DEMO_SOUNDS        0   // Play predefined sounds in loop
#define MODE_SCAN_SEQ       1   // Scan from 0 to end value sending each number
#define MODE_SINGLE_SOUND       2   // Play a single specific sound repeatedly

// Select mode here:
#define SOUND_MODE              MODE_SCAN_SEQ

//=============================================================================
// SCAN mode settings
//=============================================================================
#define SCAN_START              0       // Scan start value
#define SCAN_END                300      // Scan end value
#define SCAN_DELAY_MS           2000    // Delay between each sound (ms)

//=============================================================================
// SINGLE SOUND mode settings
//=============================================================================
#define SINGLE_SOUND_VALUE      54      // Sound value to play (0-255)
#define SINGLE_SOUND_DELAY_MS   5000    // Delay between plays (ms)

//=============================================================================
// LED for visual indication (optional - adjust for your board)
//=============================================================================
#define LED_PIN     GPIO_PC7

//=============================================================================
// Global variables
//=============================================================================
#if (SOUND_MODE == MODE_SCAN_SEQ)
static uint8_t current_sound = SCAN_START;
#endif

//=============================================================================
// User initialization
//=============================================================================
void user_init(void)
{
    // Initialize status LED (optional)
    gpio_set_func(LED_PIN, AS_GPIO);
    gpio_set_output_en(LED_PIN, 1);
    gpio_set_input_en(LED_PIN, 0);
    gpio_write(LED_PIN, 0);

    // Initialize sound module
    sound_init();

    // Set medium-high volume
    sound_volume(SOUND_VOLUME_5);
}

//=============================================================================
// Main loop - Demo Sounds Mode
//=============================================================================
#if (SOUND_MODE == MODE_DEMO_SOUNDS)
void main_loop(void)
{
    // Turn on LED to indicate sound will play
    gpio_write(LED_PIN, 1);

    // Play notification sound
    sound_play(SOUND_PLAY_NOTIFICATION);
    sleep_ms(1000);

    // Turn off LED
    gpio_write(LED_PIN, 0);
    sleep_ms(500);

    // Turn on LED
    gpio_write(LED_PIN, 1);

    // Play high beep
    sound_play(SOUND_PLAY_HIGH_BIP);
    sleep_ms(500);

    // Turn off LED
    gpio_write(LED_PIN, 0);
    sleep_ms(500);

    // Turn on LED
    gpio_write(LED_PIN, 1);

    // Play "right passed" sound
    sound_play(SOUND_PLAY_RIGHT_PASSED);
    sleep_ms(1000);

    // Turn off LED
    gpio_write(LED_PIN, 0);

    // Pause between cycles
    sleep_ms(3000);
}
#endif

//=============================================================================
// Main loop - Scan 0 to 50 Mode
//=============================================================================
#if (SOUND_MODE == MODE_SCAN_SEQ)
void main_loop(void)
{
    // Turn on LED to indicate sound will play
    gpio_write(LED_PIN, 1);

    // Send EVEN command before sound (as in original driver)
    sound_send(SOUND_CMD_EVEN);
    
    // Send current number
    sound_send(current_sound);

    // Wait for sound to play
    sleep_ms(SCAN_DELAY_MS);

    // Turn off LED
    gpio_write(LED_PIN, 0);
    sleep_ms(200);

    // Increment to next sound
    current_sound++;
    
    // If past limit, restart from beginning
    if (current_sound > SCAN_END)
    {
        current_sound = SCAN_START;
        // Longer pause before restarting cycle
        sleep_ms(3000);
    }
}
#endif

//=============================================================================
// Main loop - Single Sound Mode
//=============================================================================
#if (SOUND_MODE == MODE_SINGLE_SOUND)
void main_loop(void)
{
    // Turn on LED to indicate sound will play
    gpio_write(LED_PIN, 1);

    // Send EVEN command before sound
    sound_send(SOUND_CMD_EVEN);
    
    // Send the specific sound value
    sound_send(SINGLE_SOUND_VALUE);

    // Brief LED on time
    sleep_ms(500);

    // Turn off LED
    gpio_write(LED_PIN, 0);

    // Wait before next play
    sleep_ms(SINGLE_SOUND_DELAY_MS - 500);
}
#endif

//=============================================================================
// Interrupt handler
//=============================================================================
_attribute_ram_code_ void irq_handler(void)
{
    // No interrupts used in this example
    return;
}

//=============================================================================
// System initialization
//=============================================================================
void system_init(void)
{
    // Select internal 32kHz crystal
    blc_pm_select_internal_32k_crystal();

    // CPU wakeup initialization
    cpu_wakeup_init();

    // RF driver initialization (required for clock)
    rf_drv_init(RF_MODE_BLE_1M);

    // GPIO initialization
    gpio_init(1);

    // System clock configuration
#if (CLOCK_SYS_CLOCK_HZ == 16000000)
    clock_init(SYS_CLK_16M_Crystal);
#elif (CLOCK_SYS_CLOCK_HZ == 24000000)
    clock_init(SYS_CLK_24M_Crystal);
#else
    clock_init(SYS_CLK_24M_Crystal);
#endif
}

//=============================================================================
// Main function
//=============================================================================
_attribute_ram_code_ int main(void)
{
    // System initialization
    system_init();

    // User initialization
    user_init();

    // Enable interrupts
    irq_enable();

    // Infinite loop
    while (1)
    {
#if (MODULE_WATCHDOG_ENABLE)
        wd_clear();
#endif
        main_loop();
    }

    return 0;
}
