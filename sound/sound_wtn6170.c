/**
 * @file     sound_wtn6170.c
 * @brief    Driver para chip de som WTN6170
 *           Adaptado para usar diretamente a SDK do Telink TLSR8258
 */

#include "sound_wtn6170.h"
#include "drivers/8258/timer.h"

//=============================================================================
// Tabelas de mapeamento
//=============================================================================
static const uint8_t sound_play_vector[] = {
    SOUND_CMD_WATER,
    SOUND_CMD_ERROR,
    SOUND_CMD_EMERGENCY,
    SOUND_CMD_NOTIFICATION,
    SOUND_CMD_NOTIFICATION_2,
    SOUND_CMD_RIGHT_PASSED,
    SOUND_CMD_HIGH_BIP,
    SOUND_CMD_LOW_BATTERY
};

static const uint8_t sound_volume_vector[] = {
    224, 239, 224, 227, 230, 233, 236, 239
};

//=============================================================================
// Funções internas de protocolo
//=============================================================================

static void send_sound_1(void)
{
    sleep_us(10);
    gpio_write(SOUND_PIN_BUSY, 1);
    sleep_us(10);
}

static void send_sound_0(void)
{
    sleep_us(10);
    gpio_write(SOUND_PIN_BUSY, 0);
    sleep_us(10);
}

static void send_clk(void)
{
    gpio_write(SOUND_PIN_DATA, 1);
    sleep_us(60);
    gpio_write(SOUND_PIN_DATA, 0);
    sleep_us(60);
}

uint32_t sound_send(uint8_t record)
{
    // Pulso de start
    gpio_write(SOUND_PIN_DATA, 1);
    sleep_ms(5);
    gpio_write(SOUND_PIN_DATA, 0);
    sleep_ms(5);

    // Envia os 8 bits do comando (LSB first)
    for (uint8_t i = 0; i < 8; i++)
    {
        if ((record >> i) & 0x01)
        {
            send_sound_1();
            send_clk();
        }
        else
        {
            send_sound_0();
            send_clk();
        }
    }

    // Finaliza
    gpio_write(SOUND_PIN_DATA, 0);

    return SOUND_SUCCESS;
}

//=============================================================================
// Funções públicas
//=============================================================================

uint32_t sound_init(void)
{
    // Configura pino DATA como saída
    gpio_set_func(SOUND_PIN_DATA, AS_GPIO);
    gpio_set_output_en(SOUND_PIN_DATA, 1);
    gpio_set_input_en(SOUND_PIN_DATA, 0);
    gpio_write(SOUND_PIN_DATA, 0);

    // Configura pino BUSY como saída
    gpio_set_func(SOUND_PIN_BUSY, AS_GPIO);
    gpio_set_output_en(SOUND_PIN_BUSY, 1);
    gpio_set_input_en(SOUND_PIN_BUSY, 0);
    gpio_write(SOUND_PIN_BUSY, 0);

    return SOUND_SUCCESS;
}

uint32_t sound_stop(void)
{
    sound_send(SOUND_CMD_STOP);
    return SOUND_SUCCESS;
}

uint32_t sound_play(sound_play_e play)
{
    if (play >= SOUND_PLAY_LAST)
        return SOUND_ERROR_PLAY_NOT_SUPPORTED;

    sound_send(SOUND_CMD_EVEN);
    sound_send(sound_play_vector[play]);

    return SOUND_SUCCESS;
}

uint32_t sound_volume(sound_volume_e volume)
{
    if (volume >= SOUND_VOLUME_LAST)
        return SOUND_ERROR_VOLUME_NOT_SUPPORTED;

    sound_send(sound_volume_vector[volume]);

    return SOUND_SUCCESS;
}

