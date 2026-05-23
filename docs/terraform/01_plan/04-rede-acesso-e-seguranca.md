# 04 - Rede, Acesso e Seguranca

Este passo define a base de rede e as regras de acesso.

## VPC

Criar uma VPC dedicada ao laboratorio.

Exemplo:

- CIDR da VPC: `10.20.0.0/16`
- Subnets por zona: blocos `/24`

## Subnets

Para o primeiro desenho de baixo custo:

- Criar subnets publicas
- Criar 4 subnets em 4 zonas de disponibilidade em `us-east-1`
- Colocar um manager em cada uma das 3 primeiras zonas
- Colocar os 2 workers na quarta zona
- Associar rota para Internet Gateway

Subnets privadas podem ser adicionadas em uma evolucao futura.

## Internet Gateway

Necessario para que instancias em subnets publicas tenham acesso a internet.

Uso esperado:

- Atualizacoes do sistema
- Download de pacotes
- Download de imagens Docker
- Acesso administrativo controlado

## NAT Gateway

Nao usar no inicio.

Motivo:

- NAT Gateway adiciona custo fixo.
- O objetivo do projeto e usar o minimo de recursos gerenciados.
- Subnets publicas com Security Groups restritos atendem ao laboratorio inicial.

## Security Groups

Regras recomendadas:

- ALB publico: entrada `80/tcp` e `443/tcp` a partir da internet
- Managers: porta publicada do Traefik aberta apenas para o Security Group do ALB
- SSH `22/tcp` apenas do IP fixo do operador
- Swarm management `2377/tcp` apenas entre managers e nos autorizados
- Swarm node communication `7946/tcp` e `7946/udp` apenas entre nos do cluster
- Overlay network `4789/udp` apenas entre nos do cluster
- RDS: quando informado, Terraform cria regra no Security Group do RDS liberando a porta do banco a partir do Security Group dos nodes
- Portas de aplicacao nao devem ser abertas diretamente para a internet

O fluxo publico esperado e:

```text
Internet -> ALB 443/80 -> Traefik nos managers -> servicos no Swarm
```

## Acesso administrativo via SSH

Decisao definida:

- SSH usando key pair EC2
- Porta `22/tcp` liberada apenas para o IP fixo do operador
- Usuario padrao Ubuntu: `ubuntu`
- IP publico dinamico nas instancias e suficiente para administracao inicial

Esse acesso e para operacao direta dos nodes quando necessario, como troubleshooting, validacao do Docker e apoio ao Ansible.

Opcao futura:

- SSM Session Manager
- Sem porta SSH publica

## VPN

VPN e opcional.

Nao sera considerada pre-requisito do primeiro provisionamento. Se for adicionada depois, deve ser tratada como uma etapa propria para acesso administrativo.

## Acesso ao RDS

O RDS sera criado e gerenciado manualmente.

O Terraform do cluster sera dono dos Security Groups do cluster e podera manipular uma regra especifica no Security Group do RDS.

```text
nodes do cluster
  +-- associados ao Security Group do cluster

RDS SG
  +-- regra criada pelo Terraform:
      origem = Security Group dos nodes
      porta  = porta do banco
```

O Terraform deve receber o ID do Security Group do RDS por variavel quando o acesso ao banco for necessario.

O Terraform nao deve gerenciar o Security Group inteiro do RDS. Ele deve gerenciar apenas a regra de ingress criada para o cluster.
