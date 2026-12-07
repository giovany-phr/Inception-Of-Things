#!/bin/bash

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
ENDCOLOR='\033[0m'

# k3s installed in Server in controller mode
# This node will control and orchestrate the cluster by scheduling tasks

if curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --node-ip 192.168.56.110 --advertise-address 192.168.56.110 --flannel-iface eth1 --write-kubeconfig-mode 644" sh -; then
    echo -e "${GREEN}K3s server node successfully installed!${ENDCOLOR}"
else
    echo -e "${RED}K3s server installation failed!${ENDCOLOR}"
    exit 1
fi