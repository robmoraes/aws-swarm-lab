# 03 - Terraform State Local e Migracao Futura

Este passo define como o Terraform state sera tratado.

## Objetivo

Comecar o projeto com state local e deixar documentada a migracao futura para backend remoto.

## Decisao atual

- Usar Terraform state local no inicio.
- Nao criar bucket S3 para state neste momento.
- Nao criar tabela DynamoDB para lock neste momento.
- Manter o state fora do Git.

## Cuidados com state local

Com state local, o arquivo `terraform.tfstate` fica na maquina de execucao.

Cuidados obrigatorios:

- Nao commitar `terraform.tfstate`.
- Nao commitar `terraform.tfstate.backup`.
- Nao compartilhar o state em canais inseguros.
- Executar Terraform a partir da mesma maquina ou manter controle claro sobre qual state esta valendo.
- Fazer backup manual do state se o ambiente passar a ter recursos importantes.

## Migracao futura para S3 e DynamoDB

A migracao pode ser feita depois.

Recursos recomendados para a evolucao:

- Bucket S3 para `terraform.tfstate`
- Versionamento habilitado
- Criptografia habilitada
- Bloqueio de acesso publico
- Tabela DynamoDB para state lock

Fluxo futuro:

1. Criar bucket S3 e tabela DynamoDB.
2. Adicionar bloco `backend "s3"` na configuracao Terraform.
3. Executar `terraform init -migrate-state`.
4. Confirmar que o state foi migrado corretamente.
5. Manter o state local antigo apenas como backup temporario e depois remove-lo com cuidado.

## Formas de criar o backend no futuro

Opcoes:

- Criar manualmente pelo console AWS.
- Criar por AWS CLI.
- Criar com um Terraform separado em `infra/bootstrap`.

Decisao futura recomendada:

- Criar com Terraform separado de bootstrap.
- Manter esse state de bootstrap local ou em outro backend simples.

## Exemplo conceitual futuro

Quando a migracao for feita, o backend podera seguir este formato:

```hcl
terraform {
  backend "s3" {
    bucket         = "meu-aws-swarm-terraform-state"
    key            = "docker-swarm/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "meu-aws-swarm-terraform-lock"
    encrypt        = true
  }
}
```

Os nomes reais devem ser definidos durante a implementacao.
