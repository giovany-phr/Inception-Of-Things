#!/bin/bash

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
ENDCOLOR='\033[0m'

# Install docker
if command -v docker > /dev/null 2>&1; then
    echo -e "${GREEN} Docker already installed${ENDCOLOR}"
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

if ! id -nG "$USER" | grep docker > /dev/null 2>&1; then
    echo -e "${GREEN} Adding $USER in Docker group ${ENDCOLOR}"
    sudo usermod -aG docker "$USER"
    echo -e "${GREEN} Docker is correctly installed. ${ENDCOLOR}"
    echo -e "${YELLOW} Please reboot to apply changes. Then relaunch make up ${ENDCOLOR}"
    exit 0
fi

#install kubectl
if command -v kubectl > /dev/null 2>&1; then
    echo -e "${GREEN} kubectl already installed${ENDCOLOR}"
else
    echo -e "${GREEN} Installing kubectl.... ${ENDCOLOR}"
    curl -fLO https://dl.k8s.io/release/$(curl -Ls https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl
    if [[ ! -f "./kubectl" ]]; then
        echo -e "${RED} Error while installing kubectl! ${ENDCOLOR}"
        exit 1
    else
        chmod +x ./kubectl
        sudo mv ./kubectl /usr/local/bin/kubectl
    fi
    echo -e "${GREEN} kubectl is correctly installed \n ${ENDCOLOR}"
fi

#install k3d
if command -v k3d > /dev/null 2>&1; then
    echo -e "${GREEN} k3d already installed ${ENDCOLOR}"
else
    echo -e "${GREEN} Installing k3d.... ${ENDCOLOR}"
    curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
    if [[ ! -f "/usr/local/bin/k3d" ]]; then
        echo -e "${RED} Error while installing k3d! ${ENDCOLOR}"
        exit 1
    fi
    echo -e "${GREEN} k3d is correctly installed \n ${ENDCOLOR}"
fi

#BONUS : install helm
if command -v helm > /dev/null 2>&1; then
    echo -e "${GREEN} Helm already installed ${ENDCOLOR}"
else
    echo -e "${GREEN} Installing Helm.... ${ENDCOLOR}"
    curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
    if [[ ! -f "/usr/local/bin/helm" ]]; then
        echo -e "${RED} Error while installing Helm! ${ENDCOLOR}"
        exit 1
    fi
    echo -e "${GREEN} Helm is correcly installed \n ${ENDCOLOR}"
fi