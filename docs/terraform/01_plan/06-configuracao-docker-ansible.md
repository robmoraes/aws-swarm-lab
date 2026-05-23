# 06 - Configuracao do Docker com Ansible

Este passo prepara as instancias EC2 para rodar Docker.

## Objetivo

Instalar e configurar Docker em todos os nos do cluster.

## Sistema operacional alvo

O playbook deve assumir Ubuntu Server como base do cluster.

Isso afeta:

- Gerenciador de pacotes `apt`
- Servico `systemd`
- Instalacao do Docker a partir do repositorio oficial ou pacote adequado para Ubuntu
- Usuario administrativo padrao da AMI, normalmente `ubuntu`

## Inventario

O inventario do Ansible deve separar os hosts por papel:

```ini
[managers]
manager-1
manager-2
manager-3

[workers]
worker-1
worker-2

[swarm:children]
managers
workers
```

O inventario pode ser gerado a partir dos outputs do Terraform.

## Tarefas esperadas

Executar em todos os hosts:

- Atualizar cache de pacotes
- Instalar dependencias
- Instalar cliente NFS/EFS, se houver mount de EFS no host
- Instalar Docker Engine
- Habilitar e iniciar o servico Docker
- Adicionar usuario administrativo ao grupo Docker, se aplicavel
- Configurar hostname
- Validar conectividade entre nos

Executar para publicacao de workloads:

- Implantar Traefik como servico do Swarm.
- Restringir o Traefik aos 3 managers via constraints.
- Publicar a porta usada pelo Target Group do ALB.
- Nao configurar Let's Encrypt no Traefik.
- Nao criar nem persistir `acme.json`.

## Cuidados

O playbook deve ser idempotente.

Rodar o Ansible mais de uma vez nao deve quebrar o cluster nem reinstalar componentes desnecessariamente.

## Validacoes

Validar em todos os hosts:

```bash
docker version
docker info
systemctl status docker
```

Esses comandos devem ser executados via Ansible ou documentados para troubleshooting.
