#########################################################################################
# Makefile para exemplo de som WTN6170 - Telink TLSR8258
#########################################################################################

# Seleciona o chip
TEL_CHIP := -DCHIP_TYPE=CHIP_TYPE_8258

# Seleciona a biblioteca de link
LIBS := -llt_8258

#########################################################################################
# Configuração do caminho da SDK
# A SDK Telink_825X_SDK já está incluída na pasta sdk/
#########################################################################################
TEL_PATH := ./sdk

# Nome do projeto
PROJECT_NAME := testsound

# Porta serial para download (ajuste conforme seu sistema)
# Linux: /dev/ttyUSB0
# Windows: COM3
DOWNLOAD_PORT := /dev/ttyUSB0

#########################################################################################
# Não modifique abaixo desta linha
#########################################################################################
PROJECT_PATH := .
OUT_PATH := $(PROJECT_PATH)/out

# Adiciona include do diretório local do projeto
INCLUDE_PATHS += -I$(PROJECT_PATH)

# Verifica se a SDK existe
ifneq ($(TEL_PATH)/make/makefile, $(wildcard $(TEL_PATH)/make/makefile))
$(error "SDK not found! Please check TEL_PATH. Current: $(TEL_PATH)")
endif

# Inclui o makefile da SDK
-include $(TEL_PATH)/make/makefile

#########################################################################################
# Comandos de gravação via USB (telink_burn_tool)
#########################################################################################
# Detect OS and set commands accordingly
ifeq ($(OS),Windows_NT)
    PYTHON := python
    BURN_TOOL := $(PYTHON) tools/telink_burn_tool/telink_tool.py
else
    PYTHON := python3
    BURN_TOOL := sudo $(PYTHON) tools/telink_burn_tool/telink_tool.py
endif

FIRMWARE := $(OUT_PATH)/$(PROJECT_NAME).bin

# Ativar dispositivo
.PHONY: activate
activate:
	@echo "Ativando dispositivo Telink..."
	$(BURN_TOOL) -a

# Apagar flash
.PHONY: erase
erase:
	@echo "Apagando flash..."
	$(BURN_TOOL) -a -e

# Gravar firmware
.PHONY: flash burn
flash: all
	@echo "Gravando firmware: $(FIRMWARE)"
	$(BURN_TOOL) -a -f $(FIRMWARE)

burn: flash

# Reset do dispositivo
.PHONY: reset
reset:
	@echo "Resetando dispositivo..."
	$(BURN_TOOL) -r

# Apagar e gravar
.PHONY: flash_full
flash_full: all
	@echo "Apagando e gravando firmware..."
	$(BURN_TOOL) -a -e -f $(FIRMWARE)

# Ler flash para arquivo
.PHONY: read_flash
read_flash:
	@echo "Lendo flash para $(OUT_PATH)/flash_dump.bin..."
	$(BURN_TOOL) -a --read $(OUT_PATH)/flash_dump.bin --start 0x0000 --end 0x40000

# Ajuda
.PHONY: help
help:
	@echo ""
	@echo "=== Comandos disponiveis ==="
	@echo ""
	@echo "  make          - Compila o projeto"
	@echo "  make clean    - Limpa arquivos de compilacao"
	@echo "  make flash    - Compila e grava o firmware"
	@echo "  make burn     - Alias para flash"
	@echo "  make flash_full - Apaga tudo e grava"
	@echo "  make erase    - Apaga a flash"
	@echo "  make activate - Ativa o dispositivo"
	@echo "  make reset    - Reseta o dispositivo"
	@echo "  make read_flash - Le a flash para arquivo"
	@echo "  make help     - Mostra esta ajuda"
	@echo ""

