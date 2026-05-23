# Topologia do Lab - Subnets Publicas sem NAT

Este diagrama representa a topologia adotada para o laboratorio. A opcao por
subnets publicas e IP publico dinamico nos nodes evita o custo fixo de NAT
Gateway. Os Security Groups limitam a exposicao: workloads entram pelo ALB e
SSH e permitido somente a partir do IP administrativo autorizado.

```text
                                Internet
                                   |
                          +--------+--------+
                          | Internet Gateway|
                          +--------+--------+
                                   |
+----------------------------------------------------------------------------+
| VPC 10.20.0.0/16 - us-east-1                                               |
|                                                                            |
|       Entrada HTTP/HTTPS                                                   |
|             |                                                              |
|       +-----v-----------------------------------------------+              |
|       | Application Load Balancer publico                  |               |
|       | associado as 4 subnets / SG: 80,443 da internet    |               |
|       +-----+---------------+---------------+--------------+               |
|             |               |               |                              |
|       targets: managers A/B/C; Traefik liberado somente pelo SG do ALB     |
|             |               |               |                              |
| +-----------v-------+ +-----v-------------+ +v------------------+          |
| | Public Subnet AZ A| | Public Subnet AZ B| | Public Subnet AZ C |         |
| | rota: 0/0 -> IGW  | | rota: 0/0 -> IGW | | rota: 0/0 -> IGW  |           |
| |                   | |                  | |                    |          |
| | EC2 manager-1     | | EC2 manager-2    | | EC2 manager-3      |          |
| | IP publico dinam. | | IP publico dinam.| | IP publico dinam.  |          |
| | Traefik           | | Traefik          | | Traefik            |          |
| | EFS mount target  | | EFS mount target | | EFS mount target   |          |
| +-------------------+ +------------------+ +--------------------+          |
|                                                                            |
|                                      +------------------------------+      |
|                                      | Public Subnet AZ D           |      |
|                                      | rota: 0/0 -> IGW             |      |
|                                      |                              |      |
|                                      | EC2 worker-1 / IP publico    |      |
|                                      | EC2 worker-2 / IP publico    |      |
|                                      | EFS mount target             |      |
|                                      +------------------------------+      |
|                                                                            |
|  Comunicacao interna do Swarm pelos IPs privados da VPC:                   |
|    managers/workers <-> 2377/tcp, 7946/tcp+udp, 4789/udp                   |
|  Armazenamento: nodes autorizados -> EFS por 2049/tcp                      |
+----------------------------------------------------------------------------+

Fluxos principais:

  Publicacao:     Internet -> ALB -> Traefik nos managers -> workloads
  Saida dos nodes: EC2 com IP publico -> Internet Gateway -> Internet
  Administracao:  IP autorizado -> SSH/22 -> IP publico dinamico do node
```

## Decisao de custo

- Nao ha NAT Gateway neste desenho.
- Cada node esta em subnet publica e recebe IP publico dinamico.
- O IP publico dos nodes atende saida para downloads e acesso SSH controlado;
  nao e o endpoint de publicacao das aplicacoes.
- Esta topologia e destinada ao laboratorio e nao representa a opcao preferida
  para nodes que precisem permanecer sem IP publico.
