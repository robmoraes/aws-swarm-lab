# Fluxo Route 53, ALB e Traefik

O diagrama usa exemplos e placeholders. Substitua pelos outputs reais apenas
em anotações locais nao versionadas.

## Componentes

```text
Dominio
  example.com
  *.example.com

Route 53 / DNS externo
  aponta para:
  <alb-dns-name>

Application Load Balancer
  nome: <alb-name>
  tipo: public / internet-facing
  subnets: us-east-1a, us-east-1b, us-east-1c, us-east-1d
  security group: <alb-security-group-id>

Listeners do ALB
  :80  HTTP  -> redirect para HTTPS :443
  :443 HTTPS -> forward para target group <traefik-target-group-name>

Target Group
  nome: <traefik-target-group-name>
  tipo: instance
  protocolo: HTTP
  porta: 80
  health check: HTTP /ping
  targets: managers do Swarm

Targets registrados
  manager-1 -> <instance-id-1> -> <private-ip-1>
  manager-2 -> <instance-id-2> -> <private-ip-2>
  manager-3 -> <instance-id-3> -> <private-ip-3>
```

## Caminho da requisicao

```text
Usuario / Browser
  |
  | 1. Acessa:
  |    https://app.example.com
  v

DNS
  |
  | 2. Resolve o host pelo registro wildcard:
  |    *.example.com
  |
  | 3. Retorna o destino:
  |    <alb-dns-name>
  v

Application Load Balancer publico
  <alb-name>
  |
  | 4. Recebe conexao publica em :443
  |    Security Group do ALB permite entrada 443/tcp da internet.
  |
  | 5. Termina TLS usando o certificado ACM:
  |    <acm-certificate-arn>
  |
  | 6. Listener HTTPS encaminha para:
  |    target group <traefik-target-group-name>
  v

Target Group <traefik-target-group-name>
  |
  | 7. Escolhe um manager saudavel.
  |    Health check usa HTTP /ping na porta 80.
  |
  | 8. Envia HTTP interno para a porta 80 do manager.
  |    Security Group dos nodes aceita porta 80 apenas a partir do SG do ALB.
  v

Manager do Docker Swarm
  manager-1 / manager-2 / manager-3
  |
  | 9. Traefik recebe a requisicao HTTP.
  |    O header Host continua sendo app.example.com.
  |
  | 10. Traefik escolhe o servico do Swarm pelas labels e regra Host.
  v

Servico no Docker Swarm
  |
  | 11. Container responde para o Traefik.
  v

Traefik -> ALB -> Usuario
```

## Regras envolvidas

```text
Internet -> ALB
  80/tcp  permitido de 0.0.0.0/0
  443/tcp permitido de 0.0.0.0/0

ALB -> managers
  80/tcp permitido apenas do Security Group do ALB

Nodes -> nodes
  2377/tcp permitido entre nodes para gerenciamento Swarm
  7946/tcp permitido entre nodes para comunicacao Swarm
  7946/udp permitido entre nodes para comunicacao Swarm
  4789/udp permitido entre nodes para overlay network

Operador -> nodes
  22/tcp permitido apenas de <operator-ip>/32
```

## Diagrama resumido

```text
                         +-----------------------------+
                         | Route 53 / DNS externo      |
                         | *.example.com               |
                         +--------------+--------------+
                                        |
                                        v
                                  <alb-dns-name>
                                        |
                                        v
                         +--------------+--------------+
                         | ALB publico                 |
                         | <alb-name>                  |
                         | :80 -> redirect :443        |
                         | :443 -> target group        |
                         +--------------+--------------+
                                        |
                                        v
                         +--------------+--------------+
                         | Target Group                |
                         | <target-group-name>         |
                         | HTTP :80                    |
                         +------+-------+-------+------+
                                |       |       |
                                v       v       v
                         +------+  +----+----+  +------+
                         | mgr1 |  | mgr2    |  | mgr3 |
                         | :80  |  | :80     |  | :80  |
                         +--+---+  +----+----+  +---+--+
                            |           |           |
                            +-----------+-----------+
                                        |
                                        v
                              Traefik no Swarm
                                        |
                                        v
                              Servicos publicados
```

## Observacoes

- O ALB e o unico ponto publico de entrada para workloads.
- Os IPs publicos dos managers existem para administracao inicial via SSH, nao para publicar aplicacoes.
- O TLS publico termina no ALB.
- O trafego entre ALB e Traefik e HTTP interno inicialmente.
- O Traefik roteia com base no `Host`, por exemplo `app.example.com`.
