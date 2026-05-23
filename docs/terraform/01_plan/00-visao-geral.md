# 00 - Visao Geral do Plano

Este diretorio organiza o plano de execucao do projeto em passos numerados, na ordem logica de construcao do ambiente.

O objetivo e criar um cluster Docker Swarm na AWS com:

- 3 managers
- 2 workers
- Baixo custo
- Minimo uso de servicos gerenciados
- Infraestrutura reproduzivel com Terraform
- Configuracao do sistema operacional, Docker e Swarm com Ansible

## Papel das ferramentas

### Terraform

Responsavel por criar e manter os recursos de infraestrutura na AWS:

- VPC
- Subnets
- Internet Gateway
- Route Tables
- Security Groups
- IAM quando necessario
- EC2
- EBS
- EFS para armazenamento compartilhado dos workloads
- RDS manual/externo para bancos de dados dos workloads
- ACM para certificado wildcard publico
- ALB para entrada publica HA
- Elastic IPs somente se houver uma necessidade fora do fluxo via ALB
- Route 53, se o dominio for gerenciado pela AWS
- State local do Terraform no inicio do projeto
- S3 e DynamoDB para backend remoto do Terraform em uma evolucao futura

### Ansible

Responsavel por configurar as instancias depois do provisionamento:

- Atualizacao basica do sistema
- Instalacao do Docker
- Instalacao de clientes necessarios para EFS/NFS, se houver mount no host
- Configuracao do usuario administrativo
- Ajustes de seguranca no host
- Inicializacao do Docker Swarm
- Join dos managers e workers
- Validacoes operacionais do cluster

Ansible nao cria nem gerencia RDS. Aplicacoes que precisarem de banco devem consumir endpoints e credenciais ja existentes.

## Pre-requisitos reais

Quase todo o ambiente pode ser criado via Terraform e Ansible.

Ainda assim, existem pre-requisitos que precisam existir antes do provisionamento principal:

- Conta AWS ativa
- Credenciais AWS configuradas localmente ou via pipeline
- Permissoes IAM suficientes para criar os recursos
- Terraform instalado
- Ansible instalado
- AWS CLI instalado
- Chave SSH ou estrategia alternativa de acesso, como AWS Systems Manager
- Dominio ja registrado, caso DNS publico seja usado

O projeto comeca com state local do Terraform. Backend remoto em S3/DynamoDB pode ser criado depois e migrado em uma etapa propria.
