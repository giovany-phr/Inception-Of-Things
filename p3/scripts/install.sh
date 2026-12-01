#!/bin/bash

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
ENDCOLOR='\033[0m'

# Install docker
if command -v docker > /dev/null 2>&1; then
    echo -e "${GREEN} Docker already installed \n $(docker --version) ${ENDCOLOR}"
else
    echo -e "${GREEN} Installing Docker.... ${ENDCOLOR}"
    if curl -fsSL https://get.docker.com -o /tmp/get-docker.sh; then
        if sudo sh /tmp/get-docker.sh; then
            rm -f /tmp/get-docker.sh
            echo -e "${GREEN} Docker has been installed ${ENDCOLOR}"
        else
            rm -f /tmp/get-docker.sh
            echo -e "${RED} Docker installation failed! ${ENDCOLOR}"
            exit 1
        fi
    else
        echo -e "${RED} Docker installation script failed! ${ENDCOLOR}"
        exit 1
    fi
fi

if id -nG "$USER" | grep docker > /dev/null 2>&1; then
    echo -e "${GREEN} $USER already in Docker group ${ENDCOLOR}"
else
    echo -e "${GREEN} Adding $USER in Docker group ${ENDCOLOR}"
    sudo usermod -aG docker "$USER"
    echo -e "${GREEN} Please reboot to apply changes ${ENDCOLOR}"
fi