# 02 - Preparacao dos Hosts, Docker e EFS

## Objetivo

Preparar os cinco nodes Ubuntu com pacotes base, Docker Engine e suporte ao
armazenamento compartilhado previsto para workloads.

## Role common

Aplicar a todos os nodes:

- Configurar hostname conforme inventario.
- Atualizar cache do `apt`.
- Instalar ferramentas operacionais basicas, por exemplo `curl`, `ca-certificates`
  e utilitarios necessarios para repositorios APT.
- Garantir timezone e configuracoes basicas apenas se uma decisao explicita for tomada.
- Evitar upgrades amplos e reinicios automaticos na primeira automacao.

## Role docker

Aplicar a todos os nodes:

- Configurar repositorio oficial estavel do Docker para Ubuntu.
- Instalar Docker Engine, CLI e plugin Compose quando necessario.
- Habilitar e iniciar o servico `docker`.
- Adicionar `ubuntu` ao grupo `docker`.
- Validar que o daemon responde.

Validacoes:

```bash
docker version
docker info
systemctl is-active docker
```

## Politica de versoes

- A versao do Docker deve ser observada no primeiro provisionamento.
- Antes de ambiente com workloads persistentes, decidir se os pacotes devem
  ser fixados em uma versao especifica.
- Atualizacoes de Docker em managers devem ocorrer de forma controlada,
  preservando quorum.

## EFS

O Terraform cria o EFS e permite NFS a partir dos nodes. O Ansible deve
preparar os hosts para montagens utilizadas pelos workloads.

Primeira etapa:

- Instalar cliente NFS adequado ao Ubuntu.
- Criar o diretorio base para montagens, por exemplo `/mnt/efs`.
- Receber `efs_dns_name` via variavel gerada a partir do output Terraform.
- Montar o EFS por padrao em todos os nodes.
- Registrar a montagem em `/etc/fstab` para que ela seja refeita apos reboot.

Decisao definida:

- Usar montagem NFS padrao com `nfs-common`.
- Usar as opcoes `nfsvers=4.1,_netdev,nofail,noresvport`.
- Montar em todos os cinco nodes, permitindo que workloads com storage de
  arquivos sejam reagendados pelo Swarm.

Decisao antes do primeiro workload persistente:

- Definir subdiretorios e permissoes por workload.
- Evitar montar dados de banco no EFS.

## Idempotencia

- Reexecutar o role nao deve reinstalar Docker desnecessariamente.
- O servico Docker deve permanecer ativo.
- Qualquer montagem futura de EFS deve usar configuracao idempotente, sem
  entradas duplicadas em `/etc/fstab`.
