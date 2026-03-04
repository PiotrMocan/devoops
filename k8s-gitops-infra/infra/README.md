# Infrastructure Provisioning

This directory contains configurations to provision the base Kubernetes cluster onto your Virtual Machines using [Kubespray](https://github.com/kubernetes-sigs/kubespray).

## Prerequisites
- SSH access to all target VMs with a user possessing `sudo` privileges.
- Python 3 and Ansible installed on the orchestrating machine.
- Kubespray cloned locally.

## Setup Instructions

1. **Clone Kubespray**
```bash
git clone https://github.com/kubernetes-sigs/kubespray.git /path/to/kubespray
cd /path/to/kubespray
pip install -r requirements.txt
```

2. **Run the Wrapper Script**
The provided wrapper script (`scripts/deploy-cluster.sh`) simplifies the deployment process by pointing Kubespray to the inventory files stored in this repository.

Ensure you update `inventory/prod/inventory.ini` with your actual VM IP addresses.

```bash
cd scripts/
./deploy-cluster.sh
```

This will run the full Kubespray Ansible playbook, installing containerd, Kubernetes, core DNS, and the CNI.
