/**
 * @file     sound_wtn6170.h
 * @brief    Driver para chip de som WTN6170
 *           Adaptado para usar diretamente a SDK do Telink TLSR8258
 */

#ifndef __SOUND_WTN6170_H__
#define __SOUND_WTN6170_H__

#include <stdint.h>
#include "drivers/8258/gpio_8258.h"

//=============================================================================
// Configuração dos pinos - AJUSTE CONFORME SUA PLACA
//=============================================================================
// Pino de dados (DATA) - usado para enviar comandos ao WTN6170
#define SOUND_PIN_DATA      GPIO_PC4

// Pino de busy - usado para sinalizar estado
#define SOUND_PIN_BUSY      GPIO_PC3

//=============================================================================
// Comandos do WTN6170
//=============================================================================
#define SOUND_CMD_WATER             0
#define SOUND_CMD_ERROR             5
#define SOUND_CMD_EMERGENCY         23
#define SOUND_CMD_NOTIFICATION      53
#define SOUND_CMD_NOTIFICATION_2    53
#define SOUND_CMD_RIGHT_PASSED      54
#define SOUND_CMD_HIGH_BIP          55
#define SOUND_CMD_LOW_BATTERY       56

#define SOUND_CMD_EVEN              243
#define SOUND_CMD_STOP              254

// Notas sobre os sons:
// Chinese sounds from 1 - 27
// English sounds from 28 - 54 unless 23,53
// 53 - 56 are bips
// English/Chinese sounds 57 - 73
// Nothing since 74

//=============================================================================
// Tipos de sons disponíveis
//=============================================================================
typedef enum {
    SOUND_PLAY_WATER = 0,
    SOUND_PLAY_ERROR,
    SOUND_PLAY_EMERGENCY,
    SOUND_PLAY_NOTIFICATION,
    SOUND_PLAY_NOTIFICATION_2,
    SOUND_PLAY_RIGHT_PASSED,
    SOUND_PLAY_HIGH_BIP,
    SOUND_PLAY_LOW_BATTERY,
    SOUND_PLAY_LAST  // Marcador de fim
} sound_play_e;

//=============================================================================
// Níveis de volume (0-7)
//=============================================================================
typedef enum {
    SOUND_VOLUME_0 = 0,
    SOUND_VOLUME_1,
    SOUND_VOLUME_2,
    SOUND_VOLUME_3,
    SOUND_VOLUME_4,
    SOUND_VOLUME_5,
    SOUND_VOLUME_6,
    SOUND_VOLUME_7,
    SOUND_VOLUME_LAST  // Marcador de fim
} sound_volume_e;

//=============================================================================
// Códigos de erro
//=============================================================================
#define SOUND_SUCCESS               0
#define SOUND_ERROR_PLAY_NOT_SUPPORTED    1
#define SOUND_ERROR_VOLUME_NOT_SUPPORTED  2

//=============================================================================
// Funções públicas
//=============================================================================

/**
 * @brief  Inicializa o módulo de som (configura GPIOs)
 * @return SOUND_SUCCESS em caso de sucesso
 */
uint32_t sound_init(void);

/**
 * @brief  Toca um som específico
 * @param  play - tipo de som a tocar (ver sound_play_e)
 * @return SOUND_SUCCESS em caso de sucesso
 */
uint32_t sound_play(sound_play_e play);

/**
 * @brief  Para a reprodução do som atual
 * @return SOUND_SUCCESS em caso de sucesso
 */
uint32_t sound_stop(void);

/**
 * @brief  Ajusta o volume
 * @param  volume - nível de volume (0-7, ver sound_volume_e)
 * @return SOUND_SUCCESS em caso de sucesso
 */
uint32_t sound_volume(sound_volume_e volume);


uint32_t sound_send(uint8_t record);

#endif // __SOUND_WTN6170_H__

