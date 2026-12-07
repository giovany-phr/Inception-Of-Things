################################################################################
#                          Makefile configuration                              #
################################################################################


################################################################################
#                                 	Alias                                      #
################################################################################

VM_DEST := /home/vagrant/scripts
DEPLOYMENT_DEST := /home/vagrant/confs
SERVER_VM := ngenyS
SCRIPTS_DIR := ./scripts
DEPLOYMENT_DIR := ./confs
VAGRANT := vagrant

SERVER_IP := 192.168.56.110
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

	@echo "Deployment..."
	$(VAGRANT) upload $(DEPLOYMENT_DIR)/deploy.yaml $(DEPLOYMENT_DEST)/deploy1.yaml $(SERVER_VM)
	$(VAGRANT) upload $(DEPLOYMENT_DIR)/ingress.yaml $(DEPLOYMENT_DEST)/ingress1.yaml $(SERVER_VM)
	$(VAGRANT) upload $(DEPLOYMENT_DIR)/service.yaml $(DEPLOYMENT_DEST)/service1.yaml $(SERVER_VM)

	@echo "install k3s server mode..."
	$(VAGRANT) ssh $(SERVER_VM) -c "bash $(VM_DEST)/server.sh"
	
	@echo "set default route on eth1..."
	@$(VAGRANT) ssh $(SERVER_VM) -c "sudo ip route del default dev eth0; sudo ip route replace default via 192.168.56.1 dev eth1"
	
deployment:
	@echo "app deployment..."
	$(VAGRANT) ssh $(SERVER_VM) -c "sudo kubectl apply -f $(DEPLOYMENT_DEST)/"
	@echo "waiting for apps to be ready..."
	$(VAGRANT) ssh $(SERVER_VM) -c "sudo kubectl wait --for=condition=Available deployment --all --timeout=300s"
	@for i in $$(seq 1 60); do \
		curl -s -m 3 -H "Host: app1.com" $(SERVER_IP) | grep -q "Hello from app1" && echo "Ready: app1, app2, app3 are reacheable" && exit 0; \
		sleep 5; \
	done;\
	echo "Timeout"; exit 1


deploy: up copy-scripts deployment

check-node:
	@echo "$(CYAN)== Node ==$(RESET)"
	@$(VAGRANT) ssh $(SERVER_VM) -c "sudo kubectl get nodes -o wide"

check-system:
	@echo "$(CYAN)== kube-system (Traefik) ==$(RESET)"
	@$(VAGRANT) ssh $(SERVER_VM) -c "sudo kubectl get pods -n kube-system"

check-pods:
	@echo "$(CYAN)== Pods / Services / Ingress ==$(RESET)"
	@$(VAGRANT) ssh $(SERVER_VM) -c "sudo kubectl get pods,svc,ingress"

check-apps:
	@echo "$(CYAN)== app1.com ==$(RESET)"
	@curl -s -H "Host: app1.com" $(SERVER_IP) | grep -io "hello from app[0-9]" || echo "$(RED)app1 KO$(RESET)"
	@echo "$(CYAN)== app2.com ==$(RESET)"
	@curl -s -H "Host: app2.com" $(SERVER_IP) | grep -io "hello from app[0-9]" || echo "$(RED)app2 KO$(RESET)"
	@echo "$(CYAN)== IP seule (app3 par defaut) ==$(RESET)"
	@curl -s $(SERVER_IP) | grep -io "hello from app[0-9]" || echo "$(RED)app3 KO$(RESET)"
	@echo "$(CYAN)== Host inconnu (app3 par defaut) ==$(RESET)"
	@curl -s -H "Host: nimportequoi.com" $(SERVER_IP) | grep -io "hello from app[0-9]" || echo "$(RED)default KO$(RESET)"

check-replicas:
	@echo "$(CYAN)== Pods d'app2 ==$(RESET)"
	@$(VAGRANT) ssh $(SERVER_VM) -c "sudo kubectl get pods -l app=label_app2 -o wide"
	@echo "$(CYAN)== Repartition des requetes sur app2 ==$(RESET)"
	@for i in 1 2 3 4 5 6 7 8 9; do \
		curl -s -H "Host: app2.com" $(SERVER_IP) | grep -o "app-two-[a-z0-9-]*" | head -1; \
	done

check: check-node check-system check-pods check-apps check-replicas

help:
	@echo "$(YELLOW)Commands to use:$(RESET)"
	@echo " make up - launch VM"
	@echo " make stop - stop VM"
	@echo " make destroy - destroy VM"
	@echo " make reload - restart VM"
	@echo " make status - get VM status"
	@echo " make copy-scripts - Copy scripts"
	@echo " make deploy - start and copy scripts"

#.PHONY: up stop destroy reload status copy-scripts deploy deployment help
.PHONY: up stop destroy reload status copy-scripts deploy deployment check check-node check-system check-pods check-apps check-replicas help