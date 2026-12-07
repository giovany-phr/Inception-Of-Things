#!/bin/bash

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
ENDCOLOR='\033[0m'

# create cluster name p3Cluster
if ! command -v k3d > /dev/null 2>&1; then
    echo -e "${RED} k3d is not installed ${ENDCOLOR}"
    exit 1
else
    if k3d cluster list | grep -qw p3Cluster; then
        echo -e "${GREEN} cluster p3Cluster already exists ${ENDCOLOR}"
    else
        k3d cluster create p3Cluster \
        -p "8080:80@loadbalancer"

        echo -e "${GREEN} cluster p3Cluster has been created ${ENDCOLOR}"
    fi
fi

#create namespace argocd and dev
if ! command -v kubectl > /dev/null 2>&1; then
    echo -e "${RED} kubectl is not installed${ENDCOLOR}"
    exit 1
else
    if  kubectl get namespace argocd > /dev/null 2>&1; then
        echo -e "${GREEN} namespace argocd already exists ${ENDCOLOR}"
    else
        kubectl create namespace argocd
        echo -e "${GREEN} namespace argocd has been created ${ENDCOLOR}"
    fi

    if  kubectl get namespace dev > /dev/null 2>&1; then
        echo -e "${GREEN} namespace dev already exists ${ENDCOLOR}"
    else
        kubectl create namespace dev
        echo -e "${GREEN} namespace dev has been created ${ENDCOLOR}"
    fi
fi

#install ArgoCD into argocd namespace
echo -e "${GREEN} Installing ArgoCD....   ${ENDCOLOR}"
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.4.5/manifests/install.yaml

echo -e "${GREEN} Waiting for all pods to be ready.... ${ENDCOLOR}"
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s
kubectl rollout status statefulset/argocd-application-controller -n argocd --timeout=300s
echo -e "${GREEN} ArgoCD is correctly installed ${ENDCOLOR}"


#Bonus: create namespace gitlab
if ! command -v kubectl > /dev/null 2>&1; then
    echo -e "${RED} kubectl is not installed${ENDCOLOR}"
    exit 1
else
    if  kubectl get namespace gitlab > /dev/null 2>&1; then
        echo -e "${GREEN} namespace gitlab already exists ${ENDCOLOR}"
    else
        kubectl create namespace gitlab
        echo -e "${GREEN} namespace gitlab has been created ${ENDCOLOR}"
    fi    
fi

#Bonus: installation gitlab
echo -e "${GREEN} Launch gitlab ${ENDCOLOR}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GIT_CONF="$SCRIPT_DIR/../confs/gitlab.yaml"

if [[ ! -f "$GIT_CONF" ]]; then
    echo -e "${RED}Error: gitlab.yaml file not found!${ENDCOLOR}"
    exit 1
fi

kubectl apply -f "$GIT_CONF"
echo -e "${GREEN} Waiting to GitLab configuration ${ENDCOLOR}"
START=0
END=1200 #20min
while ! curl -sI -H "Host: gitlab.local" http://localhost:8080/users/sign_in | grep -qE "HTTP/[0-9.]+ (200|302)"; do
    if [[ $START -ge $END ]]; then
        echo -e "${RED} GitLab failedd to start (timeout) ${ENDCOLOR}"
        exit 1
    fi
    echo -e "${GREEN} GitLab is not ready, please wait.... ${ENDCOLOR}"
    sleep 10
    START=$((START + 10))  

done
echo -e "${GREEN} GitLab is ready ${ENDCOLOR}"