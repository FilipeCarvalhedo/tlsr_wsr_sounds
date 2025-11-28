import sys
import time
import array as ar
import os

import source.telink_driver as td
import argparse

__version__ = "0.3 dev"

print("")
print("BDT Software Tool " + __version__)

td.driver_init()

parser = argparse.ArgumentParser(description='Telink_Tools_BDT.py v%s - Telink BLE Device Burn' % __version__)

parser.add_argument("-a", "--activate", action="count", default=0)
parser.add_argument("-e", "--erase", action="count", default=0)
parser.add_argument("-r", "--reset", action="count", default=0)

# Selective erase option
parser.add_argument("--erase-size", help='Erase specific amount from address, ex: --erase-size 0x1000,4096')

parser.add_argument("-f", "--flash", help='Download an image to Flash, ex: -f filename')
parser.add_argument("-p", "--address", help='Set start address, ex: -p 0x3A000')
parser.add_argument("--read", help='Read flash memory to file, ex: --read output.bin')
parser.add_argument("--start", help='Start address for reading, ex: --start 0x0000')
parser.add_argument("--end", help='End address for reading, ex: --end 0x1000')
# parser.add_argument('filename', help='Firmware image')



args = parser.parse_args()
args.filename = args.flash

if args.activate:
    print("Activating: ")
    if(td.activate() == True):
        print('\033[32m', "Activate OK!", '\033[0m', sep='')

if args.reset:
    print("Activating: ")
    if(td.reset() == True):
        print('\033[32m', "Reset OK!", '\033[0m', sep='')

if args.erase:

    if td.erase_init():
        print("TC32 EVK : Swire OK")

    print("Erasing: ")

    firmware_size = 2048 #524288/16

    bar_len = 50

    for i in range(0,firmware_size,16):
        td.erase_adr(adr = i)
        hex_value = hex(i * 0x100)
        # print("Flash Sector (4K) Erase at address: " + str(hex_value))
        firmware_addr = i

        percent = (int)(firmware_addr *100 / (firmware_size - 16))
        sys.stdout.write("\r" + str(percent) + "% [\033[3;91m{0}\033[0m{1}]".format("#"*(int)(percent*bar_len/100),"="*(bar_len-(int)(percent*bar_len/100)))+"".join("0x%05x" % int(firmware_addr*256)))
        sys.stdout.flush()
    print("")

def burn(args):
    #  Try to change Baud to 921600 
    print("Burn Firmware :"  + args.filename)

    fo = open(args.filename, "rb")
    
    if args.address:
        firmware_addr = int(args.address,16)
        firmware_addr_init = firmware_addr
    else:
        firmware_addr = 0
        firmware_addr_init = 0
    firmware_size = os.path.getsize(args.filename)

    if firmware_size > 0x80000:
        print("\033[3;31mFirmware Too BIG!\033[0m")
        fo.close()

    bar_len = 50

    td.download_init()

    print("Flashing: ")

    while True:

        if(firmware_addr % 4096 == 0):
            # print("foi")
            td.download_block_init(int(firmware_addr/256))

        data = fo.read(256)
        if len(data) < 1: break

        td.donwload_adr(data, int(firmware_addr/256))

        firmware_addr += len(data)

        percent = (int)((firmware_addr - firmware_addr_init) *100 / firmware_size)
        sys.stdout.write("\r" + str(percent) + "% [\033[3;32m{0}\033[0m{1}]".format("#"*(int)(percent*bar_len/100),"="*(bar_len-(int)(percent*bar_len/100)))+"".join("0x%05x" % int(firmware_addr)))
        sys.stdout.flush()

    td.download_end()

    # telink_reboot(_port)
    print("")
    fo.close()
    # _port.close()

def erase_custom_size(args):
    """Erase specific amount of flash from an address"""
    
    if not td.activate():
        print('\033[3;31mFailed to activate device!\033[0m')
        return
    
    try:
        # Parse address and size like '0x1000,4096'
        parts = args.erase_size.split(',')
        if len(parts) != 2:
            print('\033[3;31mInvalid format. Use: 0x1000,4096\033[0m')
            return
        
        start_addr = int(parts[0].strip(), 16)
        size = int(parts[1].strip())
        
        if size <= 0:
            print('\033[3;31mSize must be greater than 0\033[0m')
            return
        
        print(f"Erasing {size} bytes from address 0x{start_addr:06X}")
        
        # Use the new erase function
        if td.erase_flash_range(start_addr, size):
            print(f'\033[3;32mSuccessfully erased {size} bytes from address 0x{start_addr:06X}\033[0m')
        else:
            print('\033[3;31mFailed to erase flash!\033[0m')
        
    except Exception as e:
        print(f'\033[3;31mError erasing flash: {e}\033[0m')

def read_flash(args):
    """Read flash memory and save to file"""
    print("Reading Flash Memory to: " + args.read)
    
    # Parse start and end addresses
    if args.start:
        start_addr = int(args.start, 16)
    else:
        start_addr = 0x0000
        
    if args.end:
        end_addr = int(args.end, 16)
    else:
        end_addr = 0x1000  # Default read 4KB
    
    print(f"Reading from 0x{start_addr:04X} to 0x{end_addr:04X} ({end_addr - start_addr} bytes)")
    
    try:
        # Read the data from flash
        data = td.read_flash_simple(start_addr, end_addr)
        
        if data is None:
            print("\033[3;31mFailed to read flash memory!\033[0m")
            return
        
        # Save to file
        with open(args.read, "wb") as fo:
            fo.write(data)
        
        print(f"\033[3;32mSuccessfully read {len(data)} bytes to {args.read}\033[0m")
        
    except Exception as e:
        print(f"\033[3;31mError reading flash: {e}\033[0m")

    td.reset()

if args.filename:
    burn(args)
    
if args.read:
    read_flash(args)

if args.erase_size:
    erase_custom_size(args)