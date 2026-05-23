# Terraform

Infraestrutura AWS para o laboratorio Docker Swarm descrito em `../../README.md` e `../../docs/terraform/01_plan`.

## Escopo

Este projeto cria:

- VPC dedicada em `us-east-1`
- 4 subnets publicas
- Internet Gateway e rota publica
- Security Groups para ALB, nodes e EFS
- 3 managers e 2 workers EC2 com Ubuntu Server AMD64
- ALB publico com listeners `80` e `443`
- Target Group apontando para os 3 managers na porta do Traefik
- EFS criptografado com mount target nas 4 subnets
- Registros Route 53 opcionais, desabilitados por padrao para permitir configuracao manual do dominio
- Regra opcional no Security Group externo do RDS, sem criar nem gerenciar RDS

O Terraform nao instala Docker e nao inicializa o Swarm. Essa etapa fica para Ansible.

## State

O state e local neste primeiro momento. Nao foi configurado backend S3/DynamoDB.

Arquivos `terraform.tfstate`, backups, `.terraform/` e `*.tfvars` estao ignorados pelo Git.

## Uso

Crie um arquivo local a partir do exemplo:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edite pelo menos:

- `operator_cidr_blocks`
- `name_prefix`, se quiser alterar o prefixo dos recursos AWS
- `existing_key_name` ou `ssh_public_key`
- `certificate_arn`, se o lookup do ACM nao for desejado
- `ubuntu_ami_id`, recomendado para evitar troca automatica da AMI em plans futuros
- mantenha `create_route53_records = false` para configurar DNS manualmente depois do ALB existir
- `create_root_domain_record`, se o dominio raiz tambem deve apontar para o ALB

Inicialize e valide:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Nao execute `terraform apply` automaticamente. O apply e uma etapa manual.

Com DNS manual, apos o apply manual use estes outputs para configurar o provedor DNS:

```bash
terraform output alb_dns_name
terraform output alb_zone_id
```

## Outputs para Ansible

O inventario dinamico do Ansible le diretamente os outputs deste projeto.
Depois do provisionamento manual, valide a integracao a partir da raiz:

```bash
cd infrastructure/ansible
./inventory/terraform_inventory.sh --list
```
