# 01 - Pre-requisitos e Inventario

## Pre-requisitos locais

- Terraform aplicado manualmente e com outputs disponiveis.
- Ansible instalado localmente.
- Pacote `python3-venv` disponivel para manter Ansible em ambiente virtual local.
- Chave privada dedicada disponivel, por exemplo em `~/.ssh/swarm-lab`.
- IP publico do operador autorizado no Security Group de SSH.
- Acesso SSH confirmado em ao menos um manager.

## Dependencia do Terraform

Na criacao da infraestrutura, as EC2 devem nascer usando uma key pair
dedicada, por exemplo `swarm-lab-admin`, criada a partir de:

```text
~/.ssh/swarm-lab.pub
```

Os outputs necessarios serao:

```bash
cd infrastructure/terraform
terraform output -json
```

Dados consumidos pelo inventario:

- IP publico de cada node para conexao SSH.
- IP privado de cada node para operacao do Swarm.
- Papel de cada node: `manager` ou `worker`.
- IP privado do `manager-1`.
- DNS e ID do EFS.

## Estrutura prevista do codigo Ansible

```text
infrastructure/ansible/
  ansible.cfg
  inventory/
    terraform_inventory.sh
    group_vars/
      all.yml
  roles/
    common/
    docker/
    efs_client/
    traefik/
  playbooks/
    site.yml
    swarm.yml
    traefik.yml
    deploy-demo.yml
    validate.yml
  templates/
    hello-stack.yml.j2
```

## Inventario alvo

```yaml
all:
  children:
    managers:
      hosts:
        manager-1:
        manager-2:
        manager-3:
    workers:
      hosts:
        worker-1:
        worker-2:
    swarm:
      children:
        managers:
        workers:
```

Cada host devera possuir:

```yaml
ansible_host: <ip_publico>
private_ip: <ip_privado>
swarm_role: manager | worker
```

Configuracao SSH comum:

```yaml
ansible_user: ubuntu
ansible_ssh_private_key_file: ~/.ssh/swarm-lab
ansible_become: true
```

## Validacao inicial

Antes de instalar pacotes:

```bash
ansible all -m ping
ansible all -m command -a "hostname"
```

Resultado esperado:

- Cinco hosts acessiveis.
- Cada host responde com o hostname correspondente ao seu papel.

## Cuidados

- O inventario gerado com IPs pode ficar fora do Git.
- Nao incluir chaves privadas, tokens de join ou secrets em arquivos versionados.
- Se o cluster for recriado, gerar novamente o inventario a partir dos novos outputs.
