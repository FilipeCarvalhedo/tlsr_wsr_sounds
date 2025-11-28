# Exemplo de Som WTN6170 para Telink TLSR8258

Este projeto demonstra como usar o chip de som WTN6170 com o microcontrolador Telink TLSR8258.

## Estrutura do Projeto

```
testsound/
├── sdk/                    -> SDK Telink_825X_SDK (incluída)
├── sound/
│   ├── sound_wtn6170.c     -> Driver do WTN6170
│   └── sound_wtn6170.h     -> Header do driver
├── app_config.h            -> Configurações do projeto
├── main.c                  -> Exemplo de uso
├── makefile                -> Makefile principal
├── project.mk              -> Configuração de objetos
└── README.md               -> Este arquivo
```

## Pré-requisitos

1. **Toolchain TC32**: Compilador para chips Telink
   - Download: [Telink Wiki](http://wiki.telink-semi.cn/wiki/IDE-and-Tools/Burning-and-Debugging-Tools-for-all-Series/)
   - Adicione ao PATH: `export PATH=$PATH:/caminho/para/tc32/bin`

2. **SDK do Telink**: Já incluída na pasta `sdk/`

3. **Python** (para ferramentas de gravação)

## Configuração

### 1. Configurar os pinos (se necessário)

Edite `sound/sound_wtn6170.h` para ajustar os pinos conforme sua placa:

```c
// Pino de dados do WTN6170
#define SOUND_PIN_DATA      GPIO_PB4

// Pino de busy do WTN6170  
#define SOUND_PIN_BUSY      GPIO_PB5
```

### 3. Configurar LED de status (opcional)

Edite `main.c` para ajustar o pino do LED:

```c
#define LED_PIN     GPIO_PC2
```

## Compilação

```bash
cd testsound
make clean
make
```

O firmware será gerado em `out/testsound.bin`

## Gravação via USB

O projeto inclui uma ferramenta de gravação via USB na pasta `tools/telink_burn_tool`.

### Pré-requisitos

```bash
pip install pyusb
```

### Comandos disponíveis

```bash
# Ver ajuda
make help

# Compilar e gravar
make flash

# Apagar tudo e gravar
make flash_full

# Apenas apagar a flash
make erase

# Apenas ativar o dispositivo
make activate

# Resetar o dispositivo
make reset

# Ler flash para arquivo
make read_flash
```

### Permissões USB (Linux)

Se tiver problemas de permissão, crie uma regra udev:

```bash
sudo nano /etc/udev/rules.d/99-telink.rules
```

Adicione:
```
SUBSYSTEM=="usb", ATTR{idVendor}=="248a", MODE="0666"
```

Recarregue:
```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

## Conexões do Hardware

```
TLSR8258          WTN6170
---------         --------
PB4 (DATA)   -->  DATA
PB5 (BUSY)   -->  (opcional, para controle)
GND          -->  GND
VCC (3.3V)   -->  VCC
```

**IMPORTANTE**: O WTN6170 geralmente opera com 3.3V. Verifique o datasheet do seu módulo.

## Sons Disponíveis

| Enum                      | Descrição           |
|---------------------------|---------------------|
| SOUND_PLAY_WATER          | Som de água         |
| SOUND_PLAY_ERROR          | Som de erro         |
| SOUND_PLAY_EMERGENCY      | Som de emergência   |
| SOUND_PLAY_NOTIFICATION   | Notificação         |
| SOUND_PLAY_HIGH_BIP       | Bip alto            |
| SOUND_PLAY_RIGHT_PASSED   | Passou correto      |
| SOUND_PLAY_LOW_BATTERY    | Bateria baixa       |

## API

```c
// Inicializa o módulo de som
uint32_t sound_init(void);

// Toca um som
uint32_t sound_play(sound_play_e play);

// Para o som atual
uint32_t sound_stop(void);

// Ajusta volume (0-7)
uint32_t sound_volume(sound_volume_e volume);
```

## Exemplo de Uso

```c
#include "sound/sound_wtn6170.h"

void user_init(void)
{
    // Inicializa
    sound_init();
    
    // Define volume
    sound_volume(SOUND_VOLUME_5);
}

void main_loop(void)
{
    // Toca notificação
    sound_play(SOUND_PLAY_NOTIFICATION);
    sleep_ms(1000);
    
    // Toca bip
    sound_play(SOUND_PLAY_HIGH_BIP);
    sleep_ms(500);
}
```

## Troubleshooting

1. **Erro "SDK not found"**: Verifique se o link simbólico `sdk` está correto
2. **Erro de compilação**: Certifique-se que tc32-elf-gcc está no PATH
3. **Som não toca**: Verifique as conexões e os pinos configurados
4. **Volume muito baixo**: Use `sound_volume(SOUND_VOLUME_7)` para volume máximo

## Licença

Este código é baseado no driver original do projeto LoopKey e na SDK da Telink Semiconductor.

# tlsr_wsr_sounds
