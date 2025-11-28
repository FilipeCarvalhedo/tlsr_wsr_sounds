#!/usr/bin/env python3
"""
Script para combinar boot_secure + lkrelay em um único firmware
Baseado na análise do telink_tool.py e generate_full_bin.sh
"""

import os
import sys
import struct
import argparse
from pathlib import Path

def read_intel_hex(hex_file):
    """Lê um arquivo Intel HEX e retorna os dados como dict {address: data}"""
    data = {}
    with open(hex_file, 'r') as f:
        for line in f:
            line = line.strip()
            if not line.startswith(':'):
                continue
            
            # Parse Intel HEX format
            byte_count = int(line[1:3], 16)
            address = int(line[3:7], 16)
            record_type = int(line[7:9], 16)
            
            if record_type == 0:  # Data record
                hex_data = line[9:9+byte_count*2]
                bytes_data = bytes.fromhex(hex_data)
                
                for i, byte in enumerate(bytes_data):
                    data[address + i] = byte
    
    return data

def create_binary_from_data(data, start_addr=0, end_addr=None):
    """Converte dados esparsos em binário contíguo"""
    if not data:
        return b''
    
    if end_addr is None:
        end_addr = max(data.keys()) + 1
    
    binary = bytearray(end_addr - start_addr)
    
    for addr, byte in data.items():
        if start_addr <= addr < end_addr:
            binary[addr - start_addr] = byte
    
    return bytes(binary)

def merge_firmwares(boot_hex, app_hex, output_file):
    """
    Combina boot_secure e lkrelay em um único firmware
    
    Mapa de memória:
    0x00000 - 0x1BFFF: boot_secure (112KB)
    0x1C000 - 0x1DFFF: boot_settings (8KB) 
    0x1E000 - 0x57FFF: lkrelay application (232KB)
    0x58000 - 0x5FFFF: lkrelay RAM init (32KB)
    """
    
    print(f"Lendo boot_secure: {boot_hex}")
    boot_data = read_intel_hex(boot_hex)
    
    print(f"Lendo lkrelay: {app_hex}")
    app_data = read_intel_hex(app_hex)
    
    # Endereços importantes
    BOOT_END = 0x1C000      # 114688 - onde termina o boot
    SETTINGS_START = 0x1C000 # 114688 - onde começam as settings
    SETTINGS_END = 0x1E000   # 122880 - onde terminam as settings
    APP_START = 0x1E000      # 122880 - onde começa a aplicação
    RAM_START = 0x58000      # 360448 - onde começa a RAM
    RAM_SIZE = 0x8000        # 32768 - tamanho da RAM
    
    # Criar firmware combinado
    combined = bytearray()
    
    # 1. Adicionar boot_secure (0x0000 - 0x1BFFF)
    print("Adicionando boot_secure...")
    boot_binary = create_binary_from_data(boot_data, 0, BOOT_END)
    combined.extend(boot_binary)
    
    # 2. Gerar boot_settings (0x1C000 - 0x1DFFF)
    # Por enquanto, preencher com zeros - seria necessário usar nrfutil
    print("Adicionando boot_settings (placeholder)...")
    settings_size = SETTINGS_END - SETTINGS_START
    combined.extend(b'\x00' * settings_size)
    
    # 3. Adicionar aplicação lkrelay (0x1E000+)
    print("Adicionando lkrelay application...")
    
    # Separar dados da aplicação (flash) e RAM
    app_flash_data = {}
    app_ram_data = {}
    
    for addr, byte in app_data.items():
        if addr < 0x8000:  # Primeiros 32KB são RAM init
            app_ram_data[addr] = byte
        else:  # Resto é flash da aplicação
            app_flash_data[addr - 0x8000] = byte  # Ajustar offset
    
    # Calcular tamanho necessário para a aplicação
    if app_flash_data:
        app_end = max(app_flash_data.keys()) + 1
        app_binary = create_binary_from_data(app_flash_data, 0, app_end)
        combined.extend(app_binary)
        
        # Preencher até a posição da RAM se necessário
        current_size = len(combined)
        if current_size < RAM_START:
            padding = RAM_START - current_size
            print(f"Adicionando {padding} bytes de padding...")
            combined.extend(b'\x00' * padding)
    
    # 4. Adicionar dados de inicialização da RAM
    if app_ram_data:
        print("Adicionando RAM initialization data...")
        ram_binary = create_binary_from_data(app_ram_data, 0, RAM_SIZE)
        combined.extend(ram_binary)
    
    # Salvar firmware combinado
    print(f"Salvando firmware combinado: {output_file}")
    with open(output_file, 'wb') as f:
        f.write(combined)
    
    print(f"Firmware combinado criado com {len(combined)} bytes")
    print(f"Boot section: 0x00000 - 0x{BOOT_END-1:05X}")
    print(f"Settings:     0x{SETTINGS_START:05X} - 0x{SETTINGS_END-1:05X}")
    print(f"Application:  0x{APP_START:05X} - 0x{RAM_START-1:05X}")
    print(f"RAM init:     0x{RAM_START:05X} - 0x{RAM_START+RAM_SIZE-1:05X}")

def main():
    parser = argparse.ArgumentParser(description='Merge boot_secure and lkrelay into single firmware')
    parser.add_argument('-b', '--boot', required=True, help='Boot secure HEX file')
    parser.add_argument('-a', '--app', required=True, help='Application (lkrelay) HEX file')
    parser.add_argument('-o', '--output', required=True, help='Output binary file')
    
    args = parser.parse_args()
    
    # Verificar se os arquivos existem
    if not os.path.exists(args.boot):
        print(f"Erro: Arquivo boot não encontrado: {args.boot}")
        sys.exit(1)
    
    if not os.path.exists(args.app):
        print(f"Erro: Arquivo aplicação não encontrado: {args.app}")
        sys.exit(1)
    
    try:
        merge_firmwares(args.boot, args.app, args.output)
        print("Sucesso! Firmware combinado criado.")
    except Exception as e:
        print(f"Erro ao combinar firmwares: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()
