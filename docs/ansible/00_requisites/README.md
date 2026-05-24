# Requisitos para Executar o Ansible

Esta etapa configura as instancias ja criadas pelo Terraform. O Ansible nao
cria recursos AWS e nao executa `terraform apply`.

## Infraestrutura existente

Antes de rodar Ansible, o Terraform precisa ter sido aplicado manualmente e
os outputs atuais precisam estar disponiveis em `infrastructure/terraform/`.

Recursos esperados:

- 3 instancias managers
- 2 instancias workers
- Security Group liberando SSH a partir do IP atual do operador
- EFS e mount targets criados
- ALB e target group configurados com health check em `/ping`

O inventario Ansible le os outputs do Terraform diretamente:

```bash
cd infrastructure/ansible
./inventory/terraform_inventory.sh --list
```

## Maquina local de controle

Ferramentas requeridas:

- `terraform`, para ler outputs
- `jq`, para gerar o inventario dinamico
- `ssh` e `ssh-keyscan`
- Python 3
- Ansible instalado no ambiente virtual local
- Collection `ansible.posix`, usada para montagem EFS persistente

Nesta maquina, o ambiente ja foi preparado em:

```text
infrastructure/ansible/.venv
infrastructure/ansible/.collections
```

Versoes instaladas nesta preparacao:

```text
ansible-core 2.19.10
ansible.posix 2.2.0
```

Para ativar:

```bash
cd infrastructure/ansible
source .venv/bin/activate
ansible --version
```

## Instalacao local em uma maquina nova

Forma convencional:

```bash
sudo apt-get install -y python3-venv
cd infrastructure/ansible
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
ansible-galaxy collection install -r requirements.yml -p .collections
```

Quando `python3-venv` nao puder ser instalado, pode ser usado `virtualenv`
instalado no escopo do usuario para criar `infrastructure/ansible/.venv`.

## Acesso SSH

As EC2 devem ser criadas usando uma key pair baseada em chave dedicada. A
chave privada permanece somente na maquina local e seu caminho e configurado
em `.env` na raiz:

```bash
cp .env-example .env
# Edite .env conforme o arquivo local, por exemplo:
SSH_KEY="${HOME}/.ssh/swarm-lab"
```

Configure em `terraform.tfvars` o key pair ou a chave publica correspondente.
Nao reutilize uma chave privada destinada a outro ambiente.

Como as instancias podem ser recriadas, suas fingerprints SSH mudam. Antes de
executar Ansible contra nodes novos, registre as fingerprints:

```bash
cd infrastructure/ansible
for host in $(./inventory/terraform_inventory.sh --list | jq -r '._meta.hostvars[].ansible_host'); do
  ssh-keygen -R "$host" -f ~/.ssh/known_hosts >/dev/null 2>&1 || true
  ssh-keyscan -H "$host" >> ~/.ssh/known_hosts
done
chmod 600 ~/.ssh/known_hosts
```

## Requisitos nos nodes

Os nodes nao precisam ter Ansible instalado.

Eles precisam ter:

- Ubuntu Server provisionado pela AMI definida no Terraform
- Acesso SSH funcional para o usuario `ubuntu`
- Python 3 para executar os modulos Ansible
- Acesso de saida a internet para baixar pacotes e imagens Docker

Os nodes atuais foram verificados respondendo via:

```text
/usr/bin/python3.12
```

## Validacoes antes da configuracao

Validar inventario:

```bash
cd infrastructure/ansible
source .venv/bin/activate
ansible-inventory --graph
```

Resultado esperado:

```text
3 managers
2 workers
```

Validar acesso SSH e Python remoto:

```bash
ansible all -m ping
```

Todos os cinco nodes devem responder com:

```text
ping: pong
```

Validar sintaxe dos playbooks:

```bash
ansible-playbook --syntax-check playbooks/site.yml
ansible-playbook --syntax-check playbooks/validate.yml
```

## Execucao

Depois que os requisitos e validacoes estiverem atendidos:

```bash
cd infrastructure/ansible
source .venv/bin/activate
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/validate.yml
```

O playbook principal:

- Instala Docker nos cinco nodes.
- Instala cliente NFS e monta o EFS em `/mnt/efs`.
- Persiste a montagem no `/etc/fstab`.
- Inicializa o Swarm e adiciona managers/workers.
- Implanta Traefik nos managers.
- Expoe `/ping` para o target group do ALB.
