# 📖 Description

This DevOps project requires to set up several environments under specific rules.

Its aim is to discover **Kubernetes** by deploying and managing clusters through **k3s** and **k3d** with containerized applications, and also automatize deployment with **ArgoCD**.

- Part1 = K3s and Vagrant
- Part2 = K3s and three simple applications
- Part3 = K3d and ArgoCD
- Bonus = Gitlab into the lab of Part3

# ⚙️ Requirements

- Vagrant
- Libvirt
- Git
Other tools will be installed with our scripts

# 💬 Usage

## p1 - K3s and Vagrant

In *p1/scripts*, modify `.env.example` name into `.env`

To launch a k3s cluster:

```
cd p1
make deploy
```

To enter the Vagrant machines, use:

```
vagrant ssh jewuS
or
vagrant ssh jewuSW
```

Don't forget to clean:
```
make destroy
```

## p2 - K3s and three applications

To launch a k3s cluster:

```
cd p2
make deploy
```

To enter the Vagrant machines, use:

```
vagrant ssh ngenyS
```

In /etc/hosts, add:
```
192.168.56.110 app1.com app2.com
192.168.56.110 app3.com
```

Open in your navigator:
- http://app1.com
- http://app2.com
- http://app3.com
- http://192.168.56.110 (it redirects to app3)

Clean:

```
make destroy
```

## p3 - K3d and ArgoCD

You can git clone this repo: *https://github.com/giovany-phr/ArgoCD-gpaupher*

Launch:

```
make all
make argocd-apply
make argocd-password
make argocd-ui
```

Log in to the ArgoCD UI with the password provided as **admin**. It should have a display of the previous GitHub repository.

The Docker image comes from Docker Hub: *https://hub.docker.com/r/wil42/playground*

Once you have modified the image in the repository in **deployment.yaml**, push your commit and synchronize in ArgoCD: it should redeploy a new pod to match the image tag.

You can also check the application tag at *http://localhost:8888*

Clean:
```
make cluster-down
```

## Bonus - Gitlab

In /etc/hosts, add:
```
127.0.0.1 gitlab.local
```

Launch:
```
make all
make gitlab-conf
make gitlab-password
make argocd-app
make argocd-password
make argocd-ui
```

You have access to Gitlab with *https://gitlab.local:8080*. Log in with the password provided as **root**.

There should be an empty repository. Copy the three configuration files from *https://github.com/giovany-phr/ArgoCD-gpaupher* into Gitlab, and push.

Open ArgoCD interface with the password provided as **admin**.

In the repo, change the Docker tag to either v1 or v2 in *deployment.yaml*, and push. ArgoCD should redeploy a new pod to match this image tag.

# Commands
### Vagrant

**Vagrant** is a powerful tool to **automatize configuration and creation of virtual machines** by setting up a Vagrantfile.

Useful Vagrant commands:

- `vagrant init` = initialize Vagrant with a Vagrantfile and ./vagrant directory
- `vagrant up` = start Vagrant environment
- `vagrant status` = get status of the Vagrant machine
- `vagrant ssh` =  connects to machine via SSH
- `vagrant ssh <machinename>` = ssh connection into the machine
- `vagrant halt` = stops the vagrant machine
- `vagrant suspend` = suspends a virtual machine (remembers state)
- `vagrant destroy` = stops and deletes all traces of the vagrant machine
- `vagrant destroy -f` = same as above, without confirmation

### Kubectl

**Kubectl** is a terminal command line tool to execute orders in Kubernetes clusters.
They often have the following syntax: `kubectl [command] [TYPE] [NAME] [flags]`

- `kubectl get nodes -o wide` = list all nodes in wide output format for more information
- `kubectl cluster-info` = display addresses of the master (server) and cluster services
- `kubectl get pods -A` = display pods from all namespaces in the cluster
- `kubectl get pods -n kube-system` = list all pods in the kube-system namespace
- `kubectl get svc` =  list all services in the current namespace
- `kubectl get ingress` = list all Ingress resources in the current namespace
- `kubectl apply -f deployment.yaml` = apply the configuration defined in deployment.yaml to the Kubernetes cluster

### Check k3s status
- `systemctl status k3s` = state of k3s server service in the Server
- `systemctl status k3s-agent` = state of k3s agent service in the Worker