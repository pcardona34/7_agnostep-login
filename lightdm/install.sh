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
### Install lightDM
### Display Manager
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

BG=fond_agnostep.png
CONFLDM=CONF/lightdm-gtk-greeter.conf
DM="lightdm"

### Wallpaper
printf "Wallpaper...\n"
if ! [ -d /usr/share/wallpapers ];then
	sudo mkdir -p /usr/share/wallpapers
fi

if [ ! -f "/usr/share/wallpapers/${BG}" ];then
	sudo cp WALLPAPERS/fond_agnostep.png /usr/share/wallpapers/
fi
ok "Done"


### Config
printf "Setting...\n"
if [ -f "${CONFLDM}" ];then
	sudo cp ${CONFLDM} /etc/lightdm/
else
	alert "The configuration file of LightDM was not found."
	exit 1
fi

if [ ! -f "$HOME/.xsession" ];then
    if [ -f "$HOME/.xinitrc" ];then
    	echo "We use your existing xinitrc as template."
    	cp "$HOME/.xinitrc" "$HOME/.xsession"
    	ok "Done"
    else
    	warning "You should run stage 6-d to set your X session first."
    	exit 1
    fi
else
	ok "Already set"
fi

ok "The Display Manager ${DM} has been set."

if systemctl status loginpanel.service &>/dev/null
then
	printf "Stopping loginpanel...\n"
	sudo systemctl stop loginpanel.service
	ok "Done"
fi

printf "Starting...\n"
if systemctl status lightdm.service &>/dev/null
then
	sudo systemctl restart lightdm.service
else
	sudo systemctl start lightdm.service
fi

### Default Runlevel
printf "Runlevel...\n"
DEFAULT=$(systemctl get-default)
if [ "$DEFAULT" == "graphical.target" ];then
    ok "The Default Runlevel Target has already been set."
    sleep 2
else
    sudo systemctl set-default graphical.target
    MSG="The System will reboot to apply the changes..."
    DELAY=5
    timer
    sudo reboot
fi

info "All was done for ${ITEM_NAME}."
sleep 2
stop
