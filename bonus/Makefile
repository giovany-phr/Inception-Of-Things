################################################################################
#                          Makefile configuration                              #
################################################################################


################################################################################
#                                 	Alias                                      #
################################################################################

SCRIPTS_FILE := ./scripts
APP_MANIFEST := ./confs/application.yaml
ARGOCD_NAMESPACE := argocd
ARGOCD_SERVER := localhost:8080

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

cluster-down:
	@echo "$(YELLOW)Deleting cluster...$(RESET)"
	@k3d cluster delete p3Cluster
	@echo "$(GREEN)Cluster deleted successfully!$(RESET)"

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

check-helm:
	@echo "$(CYAN) \n == helm version = $(RESET)"
	@helm version

# ArgoCD commands
argocd-install:
	@echo "$(CYAN)== Installing ArgoCD ==$(RESET)"
	@kubectl create namespace $(ARGOCD_NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -
	@kubectl apply -n $(ARGOCD_NAMESPACE) \
		-f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

argocd-app:
	@echo "$(CYAN)== Applying ArgoCD Application ==$(RESET)"
	@kubectl apply -f $(APP_MANIFEST)

argocd-status:
	@echo "$(CYAN)== ArgoCD pods ==$(RESET)"
	@kubectl get pods -n $(ARGOCD_NAMESPACE)

argocd-password:
	@echo "$(CYAN)== ArgoCD initial admin password ==$(RESET)"
	@kubectl -n $(ARGOCD_NAMESPACE) get secret argocd-initial-admin-secret \
		-o jsonpath="{.data.password}" | base64 -d
	@echo

argocd-ui:
	@echo "$(CYAN)== ArgoCD dashboard ==$(RESET)"
	@echo "Open https://localhost:8080"
	@kubectl port-forward svc/argocd-server -n $(ARGOCD_NAMESPACE) 8080:443

argocd-login:
	@argocd login $(ARGOCD_SERVER) \
		--username admin \
		--password "$$(kubectl -n $(ARGOCD_NAMESPACE) get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)" \
		--insecure

check-argocd:
	@echo "$(CYAN)== ArgoCD pods ==$(RESET)"
	@kubectl get pods -n argocd

	@echo "$(CYAN)== ArgoCD applications ==$(RESET)"
	@kubectl get applications -n argocd

	@echo "$(CYAN)== ArgoCD services ==$(RESET)"
	@kubectl get services -n argocd

check-all: check-docker check-kubectl check-k3d check-cluster check-argocd

help:
	@echo "$(YELLOW)Commands to use:$(RESET)"
	@echo " make up - install docker, kubectl and k3d"
	@echo " make all - install docker, kubectl, k3d and k3s cluster"
	@echo " make check-docker - check states of docker"
	@echo " make check-kubectl - check states of kubectl"
	@echo " make check-k3d - check states of k3d"
	@echo " make argocd-app - apply argoCD manifest"
	@echo " make argocd-ui - have access to argoCD UI, using localhost:8080"

.PHONY: up cluster-up cluster-down check-docker check-kubectl check-k3d check-cluster check-all help argocd-install \ 
		argocd-app argocd-status argocd-password argocd-ui agocd-login