# AWS Docker Swarm Portfolio

Projeto de infraestrutura para criacao de um cluster Docker Swarm na AWS, com foco em baixo custo, uso pessoal e demonstracao de conhecimento em provisionamento, redes, seguranca e operacao de workloads leves.

Este repositorio e uma receita publicavel de portfolio e tambem pode servir como
base para executar recursos reais em uma conta AWS. Valores operacionais devem
ser configurados apenas em arquivos locais ignorados pelo Git.

## Objetivo

Criar um cluster Docker Swarm com:

- 3 nos managers
- 2 nos workers
- Regiao padrao `us-east-1` Norte da Virginia
- Distribuicao em 4 zonas de disponibilidade
- Instancias pequenas AMD64/x86_64, adequadas para workloads leves
- Ubuntu Server como sistema operacional padrao
- Baixa dependencia de servicos gerenciados
- Infraestrutura reproduzivel e documentada
- Configuracao voltada para uso pessoal, estudos e demonstracao

## Arquitetura Alvo

```text
AWS Region: us-east-1 Norte da Virginia
|
+-- VPC
    |
    +-- Public Subnet AZ A -> Swarm Manager 1
    +-- Public Subnet AZ B -> Swarm Manager 2
    +-- Public Subnet AZ C -> Swarm Manager 3
    +-- Public Subnet AZ D -> Swarm Worker 1
    +-- Public Subnet AZ D -> Swarm Worker 2
```

> A arquitetura alvo usa 4 zonas de disponibilidade: uma zona para cada manager e uma quarta zona compartilhada pelos dois workers.

## Escopo Inicial

Recursos previstos:

- VPC dedicada para o laboratorio
- Subnets publicas para os nos do cluster
- Internet Gateway
- Tabelas de rota
- Security Groups com acesso restrito
- Instancias EC2 para managers e workers
- AMI Ubuntu Server AMD64/x86_64
- Application Load Balancer para entrada publica HA
- Certificado wildcard no AWS Certificate Manager
- EFS para armazenamento compartilhado de arquivos
- RDS manual/externo para bancos de dados dos workloads
- Traefik nos 3 managers para roteamento interno
- Docker Engine instalado nas instancias
- Inicializacao do Docker Swarm
- Join automatico ou documentado dos managers e workers
- Tags para identificacao e controle de custo

Fora do escopo inicial:

- EKS, ECS ou Kubernetes gerenciado
- ElastiCache, MSK ou outros servicos gerenciados pesados
- NAT Gateway, salvo se houver necessidade clara
- Alta disponibilidade completa para workloads criticos
- Ambiente de producao

## Principios do Projeto

### Baixo custo

O projeto deve priorizar recursos simples e baratos. A escolha das instancias, rede e armazenamento deve considerar que o ambiente sera usado em uma conta pessoal da AWS.

### Simplicidade operacional

A infraestrutura deve ser facil de criar, destruir e entender. A preferencia e por poucos componentes, nomes claros e documentacao objetiva.

### Portfolio tecnico

Mesmo sendo um ambiente pequeno, o projeto deve demonstrar boas praticas:

- Organizacao de infraestrutura como codigo
- Separacao clara de responsabilidades
- Uso de variaveis e outputs
- Regras de seguranca explicitas
- Documentacao de decisoes tecnicas
- Possibilidade de reproducao do ambiente

### Workloads leves

O cluster sera pensado para servicos pequenos, como:

- Aplicacoes web simples
- APIs de demonstracao
- Dashboards
- Ferramentas pessoais
- Portainer CE para administracao do cluster
- Gitea para repositorios e apoio ao CI/CD
- Servicos auxiliares de laboratorio

## Topologia do Docker Swarm

Managers:

- `manager-1`
- `manager-2`
- `manager-3`

Workers:

- `worker-1`
- `worker-2`

Os managers mantem o quorum do Swarm. Com 3 managers, o cluster tolera a indisponibilidade de 1 manager sem perder capacidade de gerenciamento.

## Servicos AWS Pretendidos

| Servico | Uso |
| --- | --- |
| VPC | Rede isolada para o cluster |
| EC2 | Execucao dos nos managers e workers |
| EBS | Volume raiz das instancias |
| EFS | Armazenamento compartilhado para arquivos de workloads |
| RDS | Bancos de dados gerenciados manualmente, fora do ciclo de vida do cluster |
| Security Groups | Controle de acesso de rede |
| ACM | Certificado wildcard publico para HTTPS no ALB |
| ALB | Balanceamento publico e terminacao TLS |
| IAM | Permissoes minimas para provisionamento e operacao |
| SSM Parameter Store | Opcional para parametros simples |
| Route 53 | Opcional para DNS pessoal ou demonstrativo |

## Regras de Rede

Portas comuns para Docker Swarm:

| Porta | Protocolo | Uso |
| --- | --- | --- |
| 22 | TCP | SSH administrativo restrito ao IP fixo do operador |
| 2377 | TCP | Gerenciamento do Docker Swarm |
| 7946 | TCP/UDP | Comunicacao entre nos |
| 4789 | UDP | Overlay network |

Portas de aplicacao devem ser abertas apenas quando houver workload publicado.

## Estrutura do Repositorio

Os projetos executaveis ficam agrupados em `infrastructure/`, separados da
documentacao e de relatorios de execucao:

```text
.
├── README.md
├── infrastructure/
│   ├── terraform/       # recursos AWS e outputs
│   └── ansible/         # Docker, Swarm, EFS e Traefik
├── docs/
│   ├── terraform/
│   └── ansible/
├── stacks/               # workloads publicados no Swarm
└── reports/
```

## Fluxo de Implementacao Planejado

1. Criar a base de rede na AWS.
2. Provisionar as instancias EC2.
3. Instalar Docker em todos os nos.
4. Inicializar o Swarm no primeiro manager.
5. Adicionar os demais managers ao cluster.
6. Adicionar os workers ao cluster.
7. Validar quorum, conectividade e overlay network.
8. Publicar um workload leve de demonstracao.
9. Documentar custos, decisoes e comandos operacionais.

O plano detalhado de execucao do Terraform esta em [`docs/terraform/01_plan`](docs/terraform/01_plan).
O plano de configuracao dos hosts e do Swarm com Ansible esta em [`docs/ansible/01_plan`](docs/ansible/01_plan).
A primeira aplicacao publicada pelo Swarm esta em [`stacks/homepage`](stacks/homepage).

## Comandos Terraform Uteis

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
ssh -i ~/.ssh/carlos-swarm ubuntu@$(terraform -chdir=infrastructure/terraform output -json first_manager | jq -r '.public_ip')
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

## Cuidados de Custo

Este projeto deve ser destruido quando nao estiver em uso continuo.

Boas praticas esperadas:

- Usar instancias pequenas.
- Evitar NAT Gateway quando possivel.
- Usar apenas um ALB publico para entrada HA.
- Usar volumes EBS pequenos.
- Aplicar tags de custo.
- Revisar recursos ativos apos testes.

## Aviso

Este projeto e voltado para aprendizado, portfolio e uso pessoal. Ele nao deve ser tratado como arquitetura pronta para producao sem revisao adicional de seguranca, observabilidade, backup, atualizacoes, escalabilidade e governanca.
