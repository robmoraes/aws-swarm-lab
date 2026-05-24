# Ansible

Configuracao das instancias EC2 criadas pelo Terraform para Docker Swarm e
Traefik.

## Responsabilidades

- Instala Docker Engine e suporte NFS/EFS nos nodes Ubuntu.
- Inicializa o Swarm no `manager-1`.
- Adiciona os demais managers e workers.
- Implanta Traefik nos tres managers.
- Expoe `/ping` na porta `80` para o health check do ALB.

O projeto nao cria infraestrutura AWS e nao substitui o ciclo de vida do
Terraform.

## Pre-requisitos

- Executar manualmente o Terraform antes do Ansible.
- O arquivo `../../.env` deve definir `SSH_KEY` com a chave privada das novas EC2.
- Manter o IP atual do operador liberado no Security Group do Terraform.
- Ter `terraform`, `jq`, `python3-venv` e acesso SSH local.

## Instalar Ansible localmente

A partir da raiz, crie a configuracao local se ela ainda nao existir:

```bash
cp .env-example .env
# Edite .env e informe SSH_KEY.
```

```bash
cd infrastructure/ansible
sudo apt install python3-venv
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
ansible-galaxy collection install -r requirements.yml -p .collections
```

Se `python3-venv` nao puder ser instalado localmente, use `virtualenv`
instalado no usuario para criar `.venv`; o restante dos comandos permanece
igual.

## Inventario

O inventario e dinamico, consome os outputs existentes em `../terraform` e
carrega `SSH_KEY` do arquivo `../../.env`:

```bash
cd infrastructure/ansible
ansible-inventory --graph
ansible-inventory --list
```

Ele somente funcionara depois do `terraform apply` manual criar novamente as
EC2 e produzir outputs com os IPs atuais.

## Executar configuracao

```bash
cd infrastructure/ansible
. .venv/bin/activate
ansible all -m ping
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/validate.yml
```

`site.yml` executa a ordem completa:

```text
common -> docker -> efs_client -> swarm -> traefik
```

## Servico de teste opcional

Depois que Traefik estiver saudavel no ALB, um servico simples pode validar o
roteamento wildcard:

```bash
ansible-playbook playbooks/deploy-demo.yml -e demo_enabled=true
```

Destino esperado:

```text
https://hello.carlosmoraesrodrigues.dev.br
```

## EFS

O cliente NFS e instalado e o EFS e montado por padrao em todos os nodes:

```text
/mnt/efs
```

A role registra a montagem em `/etc/fstab` usando `_netdev` e `nofail`, para
remontagem apos reinicializacao sem bloquear o boot caso o EFS esteja
temporariamente indisponivel.

Para executar sem montar o EFS em uma rodada especifica:

```bash
ansible-playbook playbooks/site.yml -e efs_mount_enabled=false
```

EFS nao deve armazenar dados primarios de banco.

## Observacoes operacionais

- O Traefik usa a imagem fixada em `group_vars/all.yml`.
- Tokens do Swarm sao recuperados apenas durante a execucao e ocultos no log.
- O ALB termina TLS; Traefik recebe HTTP interno.
- Antes de recriar instancias, execute novamente o inventario para conferir
  IPs e a chave SSH em uso.
