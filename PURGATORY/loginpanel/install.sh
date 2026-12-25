#!/bin/bash

####################################################
### AGNoStep Desktop Wizard
### (c) 2026 Patrick Cardona
###
### Thanks for the GNUstep Developers Community
### This is Free and Open Source software.
### Read License in the root directory.
####################################################

################################
### Install loginpanel
################################

################################
### VARS
SPIN='/-\|'
FIND="YES"
SCRIPTS=../../../SCRIPTS

if [ ! -d ${SCRIPTS} ];then
    echo -e "Bad path: main SCRIPTS folder was not found.\n"
    exit 1
fi

################################
### You must be superuser to install
sudo -v

### Build and Install the GNUstep Item
clear

echo -e "\nDebug status: $DEBUG"
sleep 1

if [ -n "$DISPLAY" ];then
	warning "Open a TTY (console) and try again. Do not try under a X session."
	exit 1
fi

STR="Purge old release";
subtitulo

pushd . >/dev/null
remove_ifx_app ${NAME}
sleep 1
popd >/dev/null


TOOLS=$(gnustep-config --variable=GNUSTEP_LOCAL_TOOLS)
if [ -f "$TOOLS/loginpaneld" ];then
	sudo rm -f "$TOOLS/loginpaneld"
	echo "Deamon loginpaneld was also erased."
	sleep 1
	stop
fi

clear
STR="Building and installing ${NAME}"
subtitulo

pushd . >/dev/null
cd build/${REPO} || exit 1

make -f GNUmakefile clean
clear
printf "Building...\n"
make -f GNUmakefile have-pam=yes || exit 1
ok "Done"
clear
printf "Installing...\n"
sudo -E make -f GNUmakefile install || exit 1
ok "Done"

### Pam Rules
printf "Pam Rules...\n"
sudo install -o root -g root -m 0644 \
  packaging/loginpanel.pam /etc/pam.d/loginpanel
ok "Done"  
popd >/dev/null
stop

### Install the service
printf "Installing the service...\n"
sudo cp Service/loginpanel.service /etc/systemd/system/
sudo systemctl daemon-reload
ok "Done"

if systemctl status lightdm.service &>/dev/null
then
	printf "Stopping lightdm...\n"
	sudo systemctl stop lightdm.service
	ok "Done"
fi

printf "Starting...\n"
if systemctl status loginpanel.service &>/dev/null
then
	sudo systemctl restart loginpanel.service
else
	sudo systemctl start loginpanel.service
fi
sleep 2
sudo systemctl status loginpanel.service
sudo journalctl -u loginpanel.service -b -n 40 &> "$HOME/loginpanel.log"

### Default Runlevel
printf "Runlevel...\n"
DEFAULT=$(systemctl get-default)
if [ "$DEFAULT" == "graphical.target" ];then
    ok "The Default Runlevel Target has already been set."
    sleep 2
else
    sudo systemctl set-default graphical.target
    MSG="The System will reboot to apply the changes on runlevel..."
    DELAY=5
    timer
    sudo reboot
fi

info "All was done for ${ITEM_NAME}."
sleep 2
stop
