# Plano Ansible

Esta pasta define a fase de configuracao das instancias criadas pelo Terraform.

O Terraform permanece responsavel por infraestrutura AWS. O Ansible sera
responsavel pelo estado do sistema operacional e do Docker Swarm:

- acesso SSH aos nodes
- configuracao base do Ubuntu
- instalacao do Docker Engine
- preparacao para uso de EFS
- inicializacao e join do Swarm
- deploy do Traefik nos managers
- validacao do trafego recebido pelo ALB

## Ordem de execucao

1. [00 - Escopo e Decisoes](00-escopo-e-decisoes.md)
2. [01 - Pre-requisitos e Inventario](01-prerequisitos-e-inventario.md)
3. [02 - Preparacao dos Hosts e Docker](02-hosts-docker-e-efs.md)
4. [03 - Formacao do Docker Swarm](03-formacao-do-swarm.md)
5. [04 - Traefik e Integracao com ALB](04-traefik-e-alb.md)
6. [05 - Validacao e Operacao](05-validacao-e-operacao.md)

## Regra de execucao

Os playbooks devem ser idempotentes e reexecutaveis. Tokens de join,
credenciais e secrets nao devem ser commitados.

O apply do Terraform continua sendo exclusivamente manual.
