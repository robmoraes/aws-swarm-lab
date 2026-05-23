# 09 - Operacao, Custos e Destruicao

Este passo define cuidados apos o ambiente estar criado.

## Operacao basica

Comandos uteis no manager:

```bash
docker node ls
docker service ls
docker service ps <service>
docker stack ls
docker stack services <stack>
```

## Direcao operacional

O objetivo e que SSH seja usado apenas como excecao depois que o plano completo estiver implantado.

Ferramentas previstas:

- Portainer CE para grande parte da administracao do cluster.
- Gitea hospedado no proprio cluster para repositorios e automacoes.
- Processo de CI/CD para publicar stacks e workloads no Swarm.

O SSH continua existindo como caminho de emergencia e troubleshooting, restrito ao IP fixo do operador.

## Custos

Principais fontes de custo:

- EC2
- EBS
- EFS
- RDS manual/externo
- ALB
- LCU do ALB
- IPv4 publico usado pelo ALB
- Route 53 hosted zone
- S3 do Terraform state, se backend remoto for adotado depois
- DynamoDB do Terraform lock, se backend remoto for adotado depois
- Transferencia de dados
- NAT Gateway, se for adicionado

## Boas praticas de custo

- Manter tags em todos os recursos
- Usar instancias pequenas
- Manter RDS fora do ciclo de vida do cluster
- Usar EFS apenas para dados compartilhados adequados a NFS
- Evitar NAT Gateway
- Usar apenas um ALB publico para entrada HA
- Nao usar EIP nos managers para DNS publico
- Desligar ou destruir o ambiente quando nao estiver em uso
- Configurar AWS Budgets

## Backup e state

No inicio, o Terraform state sera local.

Obrigatorio:

- Nunca commitar `terraform.tfstate` no Git
- Nunca commitar `terraform.tfstate.backup` no Git
- Preservar o arquivo de state local enquanto os recursos existirem
- Fazer backup manual do state se o ambiente passar a ter recursos importantes

Evolucao futura:

- Migrar o state para S3.
- Usar DynamoDB para lock.
- Habilitar versionamento e criptografia no bucket.

## Destruicao do ambiente

Antes de destruir:

- Remover workloads importantes
- Confirmar se ha dados persistentes em volumes
- Confirmar dados em EFS
- Confirmar que o RDS manual nao sera afetado pelo destroy do cluster
- Confirmar que o Terraform removera apenas a regra de acesso ao RDS criada para o cluster
- Conferir se algum DNS aponta para o ALB
- Conferir se ha EIPs avulsos que precisam ser liberados

Depois:

- Executar `terraform destroy` no projeto principal
- Validar no console AWS se restaram recursos cobraveis
- Se houver backend remoto no futuro, manter ou destruir conforme necessidade

## Recursos que podem sobrar

Verificar manualmente:

- EBS volumes
- EFS file systems e mount targets
- Regras de Security Group relacionadas ao RDS
- Elastic IPs
- Security Groups
- Hosted zones
- Load Balancers
- Snapshots
- Buckets S3
