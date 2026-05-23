# Topologia de Referencia - Nodes Privados com NAT por AZ

Este diagrama demonstra a evolucao de rede para um cluster em que os nodes nao
possuem IP publico. O NAT Gateway existe em cada Availability Zone para manter
a saida dos nodes privados local a zona e evitar dependencia de uma unica AZ.

```text
                                          Internet
                                             |
                                    +--------+--------+
                                    | Internet Gateway|
                                    +--------+--------+
                                             |
+--------------------------------------------------------------------------------------------------------+
| VPC - us-east-1                                                                                        |
|                                                                                                        |
| Entrada: Internet -> ALB publico nas subnets publicas -> Traefik nos managers privados                 |
|                                                                                                        |
| +----------------------+ +----------------------+ +----------------------+ +----------------------+    |
| | AZ A                 | | AZ B                 | | AZ C                 | | AZ D                 |    |
| | Public Subnet        | | Public Subnet        | | Public Subnet        | | Public Subnet        |    |
| | [ALB] [NAT-A]        | | [ALB] [NAT-B]        | | [ALB] [NAT-C]        | | [ALB] [NAT-D]        |    |
| |          ^ saida     | |          ^ saida     | |          ^ saida     | |          ^ saida     |    |
| |          |           | |          |           | |          |           | |          |           |    |
| | Private Subnet       | | Private Subnet       | | Private Subnet       | | Private Subnet       |    |
| | 0/0 -> NAT-A         | | 0/0 -> NAT-B         | | 0/0 -> NAT-C         | | 0/0 -> NAT-D         |    |
| | manager-1 / Traefik  | | manager-2 / Traefik  | | manager-3 / Traefik  | | worker-1 / worker-2  |    |
| | sem IP publico       | | sem IP publico       | | sem IP publico       | | sem IP publico       |    |
| | EFS mount target     | | EFS mount target     | | EFS mount target     | | EFS mount target     |    |
| +----------------------+ +----------------------+ +----------------------+ +----------------------+    |
|                                                                                                        |
| ALB -> managers privados: porta Traefik permitida somente pelo Security Group do ALB                   |
| Swarm interno: comunicacao entre nodes pelos IPs privados e pelo Security Group dos nodes              |
| Administracao: SSM Session Manager ou VPN, sem SSH exposto diretamente na internet                     |
+--------------------------------------------------------------------------------------------------------+

Fluxos principais:

  Publicacao:      Internet -> IGW -> ALB publico -> managers privados
  Saida na AZ A:   manager-1 -> NAT-A -> IGW -> Internet
  Saida na AZ B:   manager-2 -> NAT-B -> IGW -> Internet
  Saida na AZ C:   manager-3 -> NAT-C -> IGW -> Internet
  Saida na AZ D:   workers   -> NAT-D -> IGW -> Internet
```

## Papel do NAT neste desenho

- Os nodes privados podem iniciar conexoes para atualizacoes, pacotes,
  imagens de containers e integracoes externas sem receber IP publico.
- O NAT Gateway nao permite entrada publica direta nos nodes; a entrada de
  aplicacoes permanece concentrada no ALB.
- Um NAT Gateway por AZ preserva a saida de outras zonas caso uma AZ fique
  indisponivel e evita rotear a saida normal dos nodes por outra AZ.
- VPC endpoints podem complementar esta topologia e reduzir trafego via NAT
  para servicos AWS suportados.
