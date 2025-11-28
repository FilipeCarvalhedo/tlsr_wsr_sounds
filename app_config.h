/**
 * @file     app_config.h
 * @brief    Configuração do exemplo de som WTN6170
 */
#pragma once

#ifdef __cplusplus
extern "C" {
#endif

//=============================================================================
// Configuração do Clock
//=============================================================================
#define CLOCK_SYS_CLOCK_HZ      24000000

enum {
    CLOCK_SYS_CLOCK_1S  = CLOCK_SYS_CLOCK_HZ,
    CLOCK_SYS_CLOCK_1MS = (CLOCK_SYS_CLOCK_1S / 1000),
    CLOCK_SYS_CLOCK_1US = (CLOCK_SYS_CLOCK_1S / 1000000),
};

//=============================================================================
// Configuração de módulos
//=============================================================================
#define MODULE_WATCHDOG_ENABLE      0

//=============================================================================
// Include default config
//=============================================================================
#include "vendor/common/default_config.h"

#ifdef __cplusplus
}
#endif

