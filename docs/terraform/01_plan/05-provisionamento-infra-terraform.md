# 05 - Provisionamento da Infraestrutura com Terraform

Este passo cria os recursos principais do cluster.

## Objetivo

Provisionar a infraestrutura AWS necessaria em `us-east-1` Norte da Virginia para receber Docker e formar o Swarm.

## Recursos Terraform

Recursos esperados:

- VPC
- Subnets publicas
- Internet Gateway
- Route Tables
- Security Groups
- Key Pair, se SSH for usado
- IAM Instance Profile, se SSM ou permissoes de instancia forem usados
- EC2 para managers
- EC2 para workers
- AMI Ubuntu Server AMD64/x86_64
- ACM para certificado wildcard
- ALB publico para HTTP/HTTPS
- Target Group apontando para os managers onde o Traefik roda
- EFS para armazenamento compartilhado
- Mount target do EFS em cada uma das 4 zonas/subnets do cluster
- Regra opcional no Security Group do RDS permitindo acesso a partir do Security Group dos nodes
- EBS root volume
- Outputs para Ansible

## AMI

As instancias do cluster devem usar Ubuntu Server AMD64/x86_64.

Recomendado:

- Usar uma AMI Ubuntu Server LTS.
- Buscar a AMI dinamicamente por filtro no Terraform apenas quando `ubuntu_ami_id` nao estiver definido.
- Fixar `ubuntu_ami_id` no arquivo local de variaveis apos o primeiro `plan` validado.
- Revisar periodicamente se a AMI fixada continua aceitavel, mas atualizar somente de forma planejada.

O filtro do Terraform deve garantir:

- Arquitetura `x86_64`
- Virtualizacao HVM
- Root device EBS
- Imagem oficial da Canonical

Risco operacional:

- AMI dinamica com `most_recent = true` pode mudar quando a Canonical publicar uma nova imagem.
- Trocar a AMI de uma instancia EC2 normalmente forca substituicao do recurso.
- Substituicao automatica de managers pode afetar o quorum do Swarm.
- Substituicao simultanea de varios nodes pode causar indisponibilidade dos workloads.

Regra do projeto:

- O `plan` pode indicar a AMI inicial.
- Depois disso, `ubuntu_ami_id` deve permanecer fixo.
- Atualizar AMI e recriar nodes deve ser uma operacao manual, controlada e separada do provisionamento comum.

## EFS

O EFS deve ser criado pelo Terraform como parte da infraestrutura principal.

Recursos esperados:

- `aws_efs_file_system`
- `aws_efs_mount_target` em cada subnet/AZ do cluster
- Security Group dedicado para EFS
- Regra NFS `2049/tcp` permitindo acesso apenas a partir dos nodes autorizados

Distribuicao:

- Mount target em `us-east-1a`
- Mount target em `us-east-1b`
- Mount target em `us-east-1c`
- Mount target em `us-east-1d`

Uso previsto:

- Arquivos compartilhados
- Uploads
- Anexos
- Dados de aplicacao que sejam adequados para NFS

Nao usar EFS para armazenamento principal de bancos de dados.

## RDS

Os bancos de dados dos workloads devem usar RDS, mas o RDS sera criado e gerenciado manualmente.

O Terraform deste cluster nao deve criar:

- Instancias RDS
- Clusters RDS
- DB subnet groups do RDS manual
- Snapshots
- Parametros do banco
- Usuarios ou databases

O Terraform pode receber dados do RDS como variaveis, por exemplo:

- Endpoint do banco
- Porta
- Nome do banco
- ID do Security Group do RDS

Para manter acesso apos rebuild do cluster:

- Terraform cria o Security Group dos nodes do cluster.
- O ID do Security Group do RDS e informado por variavel.
- Terraform cria uma regra de ingress no Security Group do RDS.
- A origem da regra e o Security Group dos nodes.
- A porta da regra e a porta do banco, por exemplo `5432` para PostgreSQL ou `3306` para MySQL/MariaDB.
- No `terraform destroy`, Terraform remove essa regra.

O Terraform nao deve ser dono do Security Group inteiro do RDS. Ele deve ser dono apenas da regra criada para o cluster.

## Managers

Criar 3 instancias EC2:

- `manager-1`
- `manager-2`
- `manager-3`

Sempre que possivel, cada manager deve estar em uma zona de disponibilidade diferente.

## Workers

Criar 2 instancias EC2:

- `worker-1`
- `worker-2`

Os dois workers devem ser criados na quarta zona de disponibilidade definida para workloads.

## Outputs importantes

O Terraform deve expor informacoes para o Ansible:

- IPs publicos ou privados das instancias
- Nome dos hosts
- Papel de cada host: manager ou worker
- Primeiro manager do cluster
- Regiao `us-east-1`
- Security Group IDs
- DNS name do ALB
- ARN do certificado ACM
- ARN do Target Group do Traefik
- ID e DNS do EFS
- ID do Security Group dos nodes
- ID do Security Group do RDS, se informado

O inventario implementado le os outputs diretamente da pasta Terraform:

```bash
cd infrastructure/ansible
./inventory/terraform_inventory.sh --list
```

Opcionalmente, uma automacao futura pode persistir um inventario local, desde
que esse arquivo permaneça ignorado pelo Git.

## O que nao deve ser configurado pelo Terraform

Terraform nao deve instalar Docker nem executar comandos longos de configuracao do Swarm.

Motivo:

- Terraform deve manter estado de infraestrutura.
- Configuracao de sistema operacional e orquestracao de comandos idempotentes ficam melhor no Ansible.
