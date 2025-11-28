#!/bin/bash

# Script para combinar boot_secure + lkrelay em um firmware único
# Baseado no generate_full_bin.sh existente

Help()
{
   echo "Combina boot_secure e lkrelay em um firmware único para Telink TLSR8251"
   echo
   echo "Sintaxe: merge_firmware.sh [-b|a|o|h]"
   echo "opções:"
   echo "b     Arquivo HEX do bootloader (boot_secure)"
   echo "a     Arquivo HEX da aplicação (lkrelay)"
   echo "o     Arquivo de saída (.bin)"
   echo "h     Ajuda"
   echo
   echo "Exemplo:"
   echo "  ./merge_firmware.sh -b boot_secure.hex -a lkrelay.hex -o firmware_completo.bin"
   echo
}

while getopts "b:a:o:h" opt; do
    case $opt in
    b) BOOT_FILE="$OPTARG";;
    a) APP_FILE="$OPTARG";;
    o) OUTPUT_FILE="$OPTARG";;
    h) Help
        exit 0;;
    *) Help
       exit 1;;
    esac
done

# Verificar parâmetros obrigatórios
if [ -z "$BOOT_FILE" ] || [ -z "$APP_FILE" ] || [ -z "$OUTPUT_FILE" ]; then
    echo "Erro: Todos os parâmetros são obrigatórios"
    Help
    exit 1
fi

# Verificar se os arquivos existem
if [ ! -f "$BOOT_FILE" ]; then
    echo "Erro: Arquivo boot não encontrado: $BOOT_FILE"
    exit 1
fi

if [ ! -f "$APP_FILE" ]; then
    echo "Erro: Arquivo aplicação não encontrado: $APP_FILE"
    exit 1
fi

# Constantes de endereços (baseadas no testadr.sh)
SIZE_UNTIL_BOOT_SETTINGS=114688  # 0x1C000
FLASH_INIT_DEC=122880           # 0x1E000
RAM_SIZE_DEC=32768              # 0x8000
POS_RAM=360448                  # 0x58000

# Criar diretório temporário
mkdir -p tmp
TMP_FILE=tmp/tmp.bin

echo "=== Combinando Firmwares ==="
echo "Boot:        $BOOT_FILE"
echo "Aplicação:   $APP_FILE"
echo "Saída:       $OUTPUT_FILE"
echo

# Converter HEX para BIN se necessário
if [[ "$BOOT_FILE" == *.hex ]]; then
    echo "Convertendo boot HEX para BIN..."
    BOOT_BIN=tmp/boot_secure.bin
    if command -v tc32-elf-objcopy >/dev/null 2>&1; then
        tc32-elf-objcopy --input-target=ihex --output-target=binary "$BOOT_FILE" "$BOOT_BIN"
    elif command -v objcopy >/dev/null 2>&1; then
        objcopy --input-target=ihex --output-target=binary "$BOOT_FILE" "$BOOT_BIN"
    else
        echo "Erro: objcopy não encontrado. Instale binutils ou tc32 toolchain"
        exit 1
    fi
else
    BOOT_BIN="$BOOT_FILE"
fi

if [[ "$APP_FILE" == *.hex ]]; then
    echo "Convertendo aplicação HEX para BIN..."
    APP_BIN=tmp/lkrelay.bin
    if command -v tc32-elf-objcopy >/dev/null 2>&1; then
        tc32-elf-objcopy --input-target=ihex --output-target=binary "$APP_FILE" "$APP_BIN"
    elif command -v objcopy >/dev/null 2>&1; then
        objcopy --input-target=ihex --output-target=binary "$APP_FILE" "$APP_BIN"
    else
        echo "Erro: objcopy não encontrado. Instale binutils ou tc32 toolchain"
        exit 1
    fi
else
    APP_BIN="$APP_FILE"
fi

echo "1. Cortando bootloader até posição das configurações..."
# Cortar o bootloader até as configurações de boot
dd if="$BOOT_BIN" bs=$SIZE_UNTIL_BOOT_SETTINGS count=1 status=none > "$TMP_FILE"

echo "2. Gerando configurações de boot..."
# Gerar configurações de boot (placeholder por enquanto)
# TODO: Implementar geração correta com nrfutil se necessário
SETTINGS_SIZE=$((FLASH_INIT_DEC - SIZE_UNTIL_BOOT_SETTINGS))
dd if=/dev/zero of=tmp/boot_settings.bin count=1 bs=$SETTINGS_SIZE status=none

# Adicionar configurações ao arquivo
cat tmp/boot_settings.bin >> "$TMP_FILE"

echo "3. Adicionando aplicação..."
# Separar dados de flash e RAM da aplicação
dd if="$APP_BIN" bs=$RAM_SIZE_DEC skip=1 status=none > tmp/flash.bin
cat tmp/flash.bin >> "$TMP_FILE"

echo "4. Preenchendo até posição da RAM..."
# Calcular padding até a posição da RAM
FILE_SIZE=$(wc -c < "$TMP_FILE")
PADDING=$((POS_RAM - FILE_SIZE))

if [ $PADDING -gt 0 ]; then
    echo "   Adicionando $PADDING bytes de padding..."
    dd if=/dev/zero of=tmp/zeros.bin count=1 bs=$PADDING status=none
    cat tmp/zeros.bin >> "$TMP_FILE"
fi

echo "5. Adicionando dados de inicialização da RAM..."
# Adicionar dados de inicialização da RAM
dd if="$APP_BIN" bs=$RAM_SIZE_DEC count=1 status=none > tmp/ram.bin
cat tmp/ram.bin >> "$TMP_FILE"

# Copiar para arquivo final
cp "$TMP_FILE" "$OUTPUT_FILE"

# Mostrar informações do arquivo final
FINAL_SIZE=$(wc -c < "$OUTPUT_FILE")
echo
echo "=== Firmware Combinado Criado ==="
echo "Arquivo:     $OUTPUT_FILE"
echo "Tamanho:     $FINAL_SIZE bytes"
echo
echo "Mapa de Memória:"
echo "0x00000 - 0x1BFFF: Boot Secure ($(printf "%d" $SIZE_UNTIL_BOOT_SETTINGS) bytes)"
echo "0x1C000 - 0x1DFFF: Boot Settings ($(printf "%d" $SETTINGS_SIZE) bytes)"
echo "0x1E000 - 0x57FFF: Aplicação Flash"
echo "0x58000 - 0x5FFFF: Inicialização RAM ($(printf "%d" $RAM_SIZE_DEC) bytes)"
echo

# Limpeza
rm -rf tmp

echo "Sucesso! Agora você pode gravar o firmware completo com:"
echo "sudo python3 telink_tool.py --flash $OUTPUT_FILE"
