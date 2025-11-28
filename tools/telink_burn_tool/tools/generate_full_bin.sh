#!/bin/bash

# BOOT_FILE="../../projects/boot_secure/build/app/boot_secure-DEV_GW_MINI_TLSR8251-BOARD_GW_MINI_TLSR8251-0652-LLKFAACAAAB.bin"
# APP_FILE="../../projects/lk_gateway/build/app/lk_gateway-DEV_GW_MINI_TLSR8251-BOARD_GW_MINI_TLSR8251-0202.bin"

Help()
{
   # Display Help
   echo "Create a binary file with firmware and bootloader for tlsr8251 gateway."
   echo
   echo "Syntax: generate_full_bin [-a|b|h]"
   echo "options:"
   echo "a     Input firmware App file."
   echo "b     Input bootloader file."
   echo "h     Help function."
   echo
}


while getopts "a:b:h" opt; do
    case $opt in
    a) APP_FILE="$OPTARG";;
    b) BOOT_FILE="$OPTARG";;
    h) Help
        exit 1;;
    #\?) echo "Invalid option: -"$OPTARG"" >&2
       # exit 1;;
    #: ) echo "Option -"$OPTARG" requires an argument." >&2
       # exit 1;;
    *) Help
	exit 1;;
    esac
done

SIZE_UNTIL_BOOT_SETTINGS=114688
FLASH_INIT_DEC=122880
RAM_SIZE_DEC=32768
POS_RAM=360448
mkdir -p tmp
TMP_FILE=tmp/tmp.bin


VERS=`echo "$APP_FILE" | awk -F- '{print $NF}' | awk -F. '{NF-=1;}1' OFS='.'`
#echo $APP_FILE
echo $VERS

re='^[0-9]+$'
if ! [[ $VERS =~ $re ]] ; then
   	FINAL_BIN=full_firm.bin
else
	FINAL_BIN=full_firm_"$VERS".bin
fi

#echo $FINAL_BIN
#exit

# Cortar o bootloader info
dd if=$BOOT_FILE bs=$SIZE_UNTIL_BOOT_SETTINGS count=1 status=none > $TMP_FILE

# Gerar bootloader info
nrfutil settings generate --family NRF51 --application $APP_FILE --application-version 1 --bootloader-version 1 --bl-settings-version 1 tmp/boot_settings.hex

/opt/tc32/bin/tc32-elf-objcopy --input-target=ihex --output-target=binary tmp/boot_settings.hex tmp/boot_settings.bin

# Adicionar bootloader info no bin
cat tmp/boot_settings.bin >> $TMP_FILE 

# Adicionar zeros até chegar na aplicacao
BOOT_SIZE=`wc -c < $TMP_FILE`

N=$(($FLASH_INIT_DEC - $BOOT_SIZE))
echo $N
dd if=/dev/zero of=tmp/zeros.bin count=1 bs=$N status=none

cat tmp/zeros.bin >> $TMP_FILE



# Colocar a flash da aplicacao
dd if=$APP_FILE bs=$RAM_SIZE_DEC skip=1 status=none > tmp/flash.bin


cat tmp/flash.bin >> $TMP_FILE
# Adicionar zeros até chegar na inicialização da RAM

FILE_SIZE=`wc -c < $TMP_FILE`
N=$(($POS_RAM - $FILE_SIZE))
echo $N
dd if=/dev/zero of=tmp/zeros.bin count=1 bs=$N status=none

cat tmp/zeros.bin >> $TMP_FILE



# Colocar a inicialização da RAM

dd if=$APP_FILE bs=$RAM_SIZE_DEC count=1 status=none > tmp/ram.bin

cat tmp/ram.bin >> $TMP_FILE

cp $TMP_FILE $FINAL_BIN

rm -r tmp
