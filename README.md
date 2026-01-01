# Docker Swarm with Consul Service Discovery

A High-Availability Docker Swarm cluster (2 nodes) with Consul-based Service Discovery.

## Overview

This project provisions 2 AWS EC2 instances and configures them as a Docker Swarm cluster. It deploys HashiCorp Consul to enable service discovery via DNS.

*   **Node A**: Swarm Manager + Consul Server
*   **Node B**: Swarm Worker + Consul Agent

DNS queries for `*.service.consul` from any container are resolved by the local Consul agent.

## Architecture Highlights

*   **Service Discovery**: Containers use the Docker Bridge IP (`172.17.0.1`) for DNS.
*   **DNS Routing**: Host `systemd-resolved` listens on `172.17.0.1` and forwards `.consul` queries to `127.0.0.1:8600` (Consul).
*   **Security**: Dedicated VPC, Strict Security Groups (allowing only SSH and Internal Traffic), Clients use mTLS for Docker access.

## Prerequisites

*   Terraform >= 1.0
*   Ansible >= 2.9
*   AWS Credentials configured (`~/.aws/credentials`)

## Deployment Instructions

### 1. Infrastructure (Terraform)

Provision the EC2 instances and Network.

```bash
cd infrastructure
terraform init
terraform apply -auto-approve
```

```

### 1.1 Configure Terraform Variables (Optional)

You can restrict access or change instance types in `infrastructure/terraform.tfvars`:

```hcl
whitelist_ip    = "203.0.113.5/32"  # Restrict SSH/API access to your IP
instance_count  = 2
public_key_path = "~/.ssh/your_key.pub"
```

### 2. Configure Inventory

1.  Get the instance IPs from the Terraform output:
    ```bash
    terraform output
    ```
2.  Update `configuration/inventory.ini` with the new IPs and your SSH key path:
    ```ini
    [node_a]
    node-a ansible_host=<NODE_A_IP> ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/<YOUR_KEY>

    [node_b]
    node-b ansible_host=<NODE_B_IP> ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/<YOUR_KEY>
    ```

### 3. Configuration (Ansible)

Run the playbook to install Docker, configure Swarm, and deploy Consul.

```bash
cd configuration
ansible-playbook playbook.yml
```

## Verification

The playbook includes an automated verification step (`Validation Service Discovery from Node B`).

To run verification manually (without running the full playbook), you can use ad-hoc Ansible commands or verify directly on the node:

```bash
# Check DNS from Node B
ssh ubuntu@<NODE_B_IP> "docker exec \$(docker ps -q -f name=busybox-test) nslookup nginx-test.service.consul"
```

Expected Output:
*   **DNS**: `nslookup nginx-test.service.consul` -> Returns IP `10.0.1.x`.
*   **HTTP**: `wget http://nginx-test.service.consul:80` -> Returns NGINX Welcome Page.

## Troubleshooting

*   **DNS Fails?** Check `systemctl status systemd-resolved` on the nodes.
*   **Consul Join Fails?** Check Security Groups (Ensure `-1` protocol is allowed for `self`).
*   **Containers Fails?** Check `docker service ls` and `docker service logs <id>`.
