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

## Operacao do Ambiente

Este fluxo cria a infraestrutura AWS com Terraform e configura Docker Swarm,
EFS e Traefik com Ansible. Execute os comandos a partir da raiz do repositorio,
exceto onde houver `cd` explicito.

### Pre-requisitos

- Perfil AWS local configurado com o mesmo nome informado em `aws_profile`.
- `terraform`, `jq`, `python3-venv`, `ssh` e acesso a internet instalados.
- Chave privada informada em `SSH_KEY` no arquivo local `.env`, correspondente ao key pair configurado no Terraform.
- Certificado ACM emitido para o dominio, ou `certificate_arn` configurado manualmente.
- Arquivo de state local preservado enquanto existirem recursos AWS criados por este projeto.

Na primeira execucao, prepare as variaveis Terraform e o ambiente Ansible:

```bash
cp .env-example .env
# Edite .env e informe o caminho local da chave privada SSH.

cp infrastructure/terraform/terraform.tfvars.example infrastructure/terraform/terraform.tfvars
# Edite terraform.tfvars: perfil AWS, IP do operador, key pair/chave publica, dominio/certificado e DNS.

cd infrastructure/ansible
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
ansible-galaxy collection install -r requirements.yml -p .collections
cd ../..
```

`.env`, `terraform.tfvars`, o state e o ambiente virtual sao locais e nao
devem ser commitados. O arquivo `.env-example` documenta somente nomes e
valores ilustrativos para quem clonar o repositorio.

### Subir a infraestrutura

1. Inicialize e revise o plano Terraform:

```bash
terraform -chdir=infrastructure/terraform init
terraform -chdir=infrastructure/terraform fmt -check
terraform -chdir=infrastructure/terraform validate
terraform -chdir=infrastructure/terraform plan
```

2. Depois de revisar o plano, crie manualmente os recursos AWS:

```bash
terraform -chdir=infrastructure/terraform apply
terraform -chdir=infrastructure/terraform output
```

3. Se o DNS nao for gerenciado pelo Terraform, use `alb_dns_name` e
   `alb_zone_id` para apontar os aliases ao ALB antes de validar URLs publicas:

```bash
terraform -chdir=infrastructure/terraform output -raw alb_dns_name
terraform -chdir=infrastructure/terraform output -raw alb_zone_id
```

4. Registre as fingerprints SSH das novas instancias e configure o cluster com Ansible:

```bash
cd infrastructure/ansible
. .venv/bin/activate
for host in $(./inventory/terraform_inventory.sh --list | jq -r '._meta.hostvars[].ansible_host'); do
  ssh-keygen -R "$host" -f ~/.ssh/known_hosts >/dev/null 2>&1 || true
  ssh-keyscan -H "$host" >> ~/.ssh/known_hosts
done
chmod 600 ~/.ssh/known_hosts
ansible-inventory --graph
ansible all -m ping
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/validate.yml
cd ../..
```

5. Para publicar a homepage depois de Traefik e DNS estarem ativos:

```bash
./stacks/homepage/deploy.sh
./stacks/homepage/status.sh
./stacks/homepage/verify.sh
```

### Derrubar a infraestrutura

Antes do destroy, confirme dados que precisam ser preservados no EFS, remova
workloads publicados e confira referencias DNS ao ALB. O RDS e externo ao
ciclo de vida deste projeto; quando configurado, o Terraform remove apenas a
regra de acesso criada para o cluster.

```bash
# Execute somente se a homepage tiver sido publicada.
./stacks/homepage/remove.sh

terraform -chdir=infrastructure/terraform plan -destroy
terraform -chdir=infrastructure/terraform destroy
```

O Ansible nao derruba recursos AWS. Apos o `destroy`, valide na conta AWS se
nao restaram ALB, EFS, volumes EBS, Security Groups, snapshots ou recursos DNS
cobraveis que devam ser removidos manualmente.

### Consulta e diagnostico

Comandos para outputs, acesso SSH, EFS e inspecao do ALB estao em
[`docs/terraform/util/commands.md`](docs/terraform/util/commands.md).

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
