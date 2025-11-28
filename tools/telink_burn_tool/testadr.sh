
PATH_NRFUTIL=/home/filipe/Projetos/loop/loopkey-nrf51/tools/pc-nrfutil/build/lib.linux-x86_64-2.7/nordicsemi


NRFUTIL="python2.7 $PATH_NRFUTIL/__main__.py"

DEV_PATH=../../version/dev
BOARD_PATH=../../version/board

DEV=`cat ../../version/configure.txt | grep -v "^#" | grep DEV_PROJECT | awk -F ' ' '{print $2}' | tail -n 1`
if [ -z "$DEV" ]; then
        if [ -f "$DEV_PATH" ]; then
                DEV=`cat $DEV_PATH`
        else
                echo "There is no dev defined. Try to check the configure file or set an environment variable."
        fi
fi

BOARD=`cat ../../version/configure.txt | grep -v "^#" | grep BOARD_PROJECT | awk -F ' ' '{print $2}' | tail -n 1`
if [ -z "$BOARD" ]; then
        if [ -f "$BOARD_PATH" ]; then
                BOARD=`cat $BOARD_PATH`
        else
                echo "There is no board defined. Try to check the configure file or set an environment variable."
        fi
fi

APP_PATH=../../projects/lkrelay/build/app/

BS=/tmp/bl_settings.hex

VERSION_PATH=../../version/version.txt
HEX_PATH=tmp/hex

ver_project=`cat $VERSION_PATH | grep "VERSION_PROJECT" | awk '{print $2}'`
ver_app=`cat $VERSION_PATH | grep "VERSION_APP" | awk '{print $2}'`
ver_bl=`cat $VERSION_PATH | grep "VERSION_BL" | awk '{print $2}'`

APP=lkrelay-"$DEV"-"$BOARD"-"$ver_project".hex

$NRFUTIL settings generate --family NRF51 --application $APP_PATH/$APP --application-version ${ver_app} --bootloader-version ${ver_bl} --bl-settings-version 1 $BS

APP=lkrelay-"$DEV"-"$BOARD"-"$ver_project".bin

/opt/tc32/bin/tc32-elf-objcopy -I ihex -O binary /tmp/bl_settings.hex /tmp/bl_settings.bin

sudo python3 telink_tool_adr.py -a

sudo python3 telink_tool_adr.py --flash $APP_PATH/$APP -p 0x1E000
sudo python3 telink_tool_adr.py --flash /tmp/bl_settings.bin -p 0x1C000

sudo python3 telink_tool_adr.py -r
