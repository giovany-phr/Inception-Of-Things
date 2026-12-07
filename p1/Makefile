################################################################################
#                          Makefile configuration                              #
################################################################################


################################################################################
#                                 	Alias                                      #
################################################################################

VM_DEST := /home/vagrant/scripts
SERVER_VM := jewuS
WORKER_VM := jewuSW
SCRIPTS_DIR := ./scripts
VAGRANT := vagrant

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
	@$(VAGRANT) up

stop:
	@$(VAGRANT) halt

destroy:
	@$(VAGRANT) destroy -f
	@rm -rf .vagrant

reload:
	@$(VAGRANT) reload

status:
	@$(VAGRANT) status

copy-scripts:
	@echo "Copying server.sh..."
	$(VAGRANT) upload $(SCRIPTS_DIR)/server.sh $(VM_DEST)/server.sh $(SERVER_VM)
	$(VAGRANT) upload $(SCRIPTS_DIR)/.env $(VM_DEST)/.env $(SERVER_VM)
	
	@echo "install k3s server mode..."
	$(VAGRANT) ssh $(SERVER_VM) -c "bash $(VM_DEST)/server.sh"
	
	@echo "get K3S_TOKEN..."
	@TOKEN=$$($(VAGRANT) ssh $(SERVER_VM) -c "sudo cat /var/lib/rancher/k3s/server/node-token" | tr -d '\r\n'); \
	if [ -z "$$TOKEN" ]; then \
		echo "$(RED)Token not found$(RESET)"; \
		exit 1; \
	fi; \
	sed -i "s|^K3S_TOKEN=.*|K3S_TOKEN=$$TOKEN|" $(SCRIPTS_DIR)/.env

	@echo "Copying worker.sh..."
	$(VAGRANT) upload $(SCRIPTS_DIR)/worker.sh $(VM_DEST)/worker.sh $(WORKER_VM)
	$(VAGRANT) upload $(SCRIPTS_DIR)/.env $(VM_DEST)/.env $(WORKER_VM)
	
	@echo "install k3s agent mode..."
	$(VAGRANT) ssh $(WORKER_VM) -c "bash $(VM_DEST)/worker.sh"
	
	@echo "set default route on eth1..."
	@$(VAGRANT) ssh $(SERVER_VM) -c "sudo bash -c 'while ip route show default | grep -q default; do ip route del default; done; ip route add default via 192.168.56.1 dev eth1'"
	@$(VAGRANT) ssh $(WORKER_VM) -c "sudo bash -c 'while ip route show default | grep -q default; do ip route del default; done; ip route add default via 192.168.56.1 dev eth1'"

deploy: up copy-scripts

help:
	@echo "$(YELLOW)Commands to use:$(RESET)"
	@echo " make up - launch VM"
	@echo " make stop - stop VM"
	@echo " make destroy - destroy VM"
	@echo " make reload - restart VM"
	@echo " make status - get VM status"
	@echo " make copy-scripts - Copy scripts"
	@echo " make deploy - start and copy scripts"

.PHONY: up stop destroy reload status copy-scripts deploy help