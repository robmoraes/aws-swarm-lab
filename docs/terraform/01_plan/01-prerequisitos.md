# 01 - Pre-requisitos

Este passo define o que precisa estar disponivel antes de criar as instancias e instalar Docker.

## Conta AWS

Necessario:

- Conta AWS ativa
- Acesso administrativo ou permissoes equivalentes para provisionar recursos
- Regiao `us-east-1` Norte da Virginia disponivel para uso
- Limites de EC2 suficientes para 5 instancias pequenas

Recomendado:

- Usar uma conta pessoal separada de ambientes profissionais
- Ativar MFA no usuario raiz e nos usuarios administrativos
- Criar um budget de alerta de custo
- Aplicar tags padrao nos recursos

## Acesso via AWS CLI

Necessario:

- AWS CLI instalado
- Perfil configurado, por exemplo `aws configure --profile pessoal`
- Credenciais com permissao para Terraform criar recursos

O Terraform deve usar esse perfil ou credenciais equivalentes via variaveis de ambiente.

## IAM

Para portfolio e uso pessoal, existem duas abordagens possiveis:

- Usar um usuario IAM com permissoes administrativas durante o desenvolvimento.
- Criar uma policy mais restrita para o Terraform.

A opcao mais simples para iniciar e usar um usuario IAM administrativo com MFA na conta pessoal. Depois que o projeto estabilizar, a permissao pode ser reduzida.

## Ferramentas locais

Necessario:

- Terraform
- Ansible
- AWS CLI
- Cliente SSH
- Git

Opcional:

- `jq` para tratar saidas JSON
- `make` para padronizar comandos
- `pre-commit` para validacoes locais

## Dominio e DNS

Voce informou que ja possui um dominio.

Antes de automatizar DNS, decidir:

- O dominio sera hospedado no Route 53?
- O dominio continuara em outro provedor?
- Sera usado apenas um subdominio para o cluster?

Exemplo recomendado:

- Manter o dominio principal onde esta hoje, se ja estiver funcionando.
- Delegar um subdominio para Route 53, por exemplo `lab.seudominio.com`.
- Terraform passa a gerenciar apenas a hosted zone desse subdominio.

DNS nao e pre-requisito para criar o cluster. Ele e necessario apenas para publicar servicos com nomes amigaveis.

## Chave SSH e IP fixo do operador

Para configurar as instancias com Ansible, e necessario acesso aos hosts.

Decisao definida:

- Usar SSH com key pair EC2 no inicio do projeto.
- Liberar `22/tcp` no Security Group apenas para o IP fixo do operador.
- Usar o usuario padrao da AMI Ubuntu, normalmente `ubuntu`.

SSM Session Manager pode ser adicionado depois como evolucao, mas nao e pre-requisito do primeiro provisionamento.

## Terraform state

Decisao definida:

- Comecar com Terraform state local.
- Nao usar S3 para state no primeiro momento.
- Nao usar DynamoDB para lock no primeiro momento.
- Nao commitar `terraform.tfstate` no Git.

Motivo:

- O projeto sera gerenciado localmente no inicio.
- Reduz pre-requisitos antes do primeiro provisionamento.
- Permite validar a arquitetura antes de adicionar backend remoto.

Migracao futura:

- Criar bucket S3 para state.
- Criar DynamoDB para lock.
- Configurar backend `s3`.
- Migrar o state com `terraform init -migrate-state`.
