# Comandos Terraform Uteis

Os comandos abaixo podem ser executados a partir da raiz do repositorio.

Ver todos os outputs atuais:

```bash
terraform -chdir=infrastructure/terraform output
```

Descobrir o IP publico do primeiro manager:

```bash
terraform -chdir=infrastructure/terraform output -json first_manager | jq -r '.public_ip'
```

Conectar no primeiro manager com a chave dedicada:

```bash
. ./.env
ssh -i "${SSH_KEY}" ubuntu@$(terraform -chdir=infrastructure/terraform output -json first_manager | jq -r '.public_ip')
```

Listar IPs publicos, IPs privados e papeis de todos os nodes:

```bash
terraform -chdir=infrastructure/terraform output -json nodes | jq
```

Obter o destino atual para configurar ou atualizar os aliases DNS:

```bash
terraform -chdir=infrastructure/terraform output -raw alb_dns_name
terraform -chdir=infrastructure/terraform output -raw alb_zone_id
```

Obter os dados do EFS:

```bash
terraform -chdir=infrastructure/terraform output -raw efs_id
terraform -chdir=infrastructure/terraform output -raw efs_dns_name
```

Validar mudancas Terraform sem aplicar:

```bash
terraform -chdir=infrastructure/terraform validate
terraform -chdir=infrastructure/terraform plan
```

Gerar saida JSON para automacao ou inspecao:

```bash
terraform -chdir=infrastructure/terraform output -json
```

`terraform apply` e `terraform destroy` sao operacoes exclusivamente manuais.
