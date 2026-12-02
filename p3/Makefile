################################################################################
#                          Makefile configuration                              #
################################################################################


################################################################################
#                                 	Alias                                      #
################################################################################

SCRIPTS_FILE := ./scripts

################################################################################
#                                   Colors                                     #
################################################################################

BLACK 	= \033[0;30m
RED 	= \033[0;31m
GREEN 	= \033[0;32m
YELLOW 	= \033[0;33m
BLUE 	= \033[0;34m
PURPLE 	= \033[0;35m
CYAN 	= \033[0;36m
RESET 	= \033[0m

################################################################################
#                                    Rules                                     #
################################################################################

up:
	@echo "Installing environment..."
	@bash ${SCRIPTS_FILE}/install.sh

cluster-up:
	@bash ${SCRIPTS_FILE}/set_cluster.sh

all : up cluster-up

check-docker:
	@echo "$(CYAN)== Docker version ==$(RESET)"
	@docker --version
	@echo "$(CYAN) \n == Docker groups ==$(RESET)"
	@groups
	@echo "$(CYAN) \n == Docker test ==$(RESET)"
	@docker run --rm hello-world

check-kubectl:
	@echo "$(CYAN)== kubectl version ==$(RESET)"
	@kubectl version --client
#	kubectl get pods --namespace kube-system

check-k3d:
	@echo "$(CYAN) \n == k3d version ==$(RESET)"
	@k3d version

check-cluster:
	@echo "$(CYAN) \n == cluster list ==$(RESET)"
	@k3d cluster list
	
	@echo "$(CYAN) \n == namespaces list ==$(RESET)"
	@kubectl get namespace

	@echo "$(CYAN) \n == pods status ==$(RESET)"
	@kubectl get pods -n argocd

	
check-all: check-docker check-kubectl check-k3d check-cluster

help:
	@echo "$(YELLOW)Commands to use:$(RESET)"
	@echo " make up - install docker, kubectl and k3d"
	@echo " make check-docker - check states of docker"
	@echo " make check-kubectl - check states of kubectl"
	@echo " make check-k3d - check states of k3d"

.PHONY: up check-docker check-kubectl check-k3d check-cluster check-all help