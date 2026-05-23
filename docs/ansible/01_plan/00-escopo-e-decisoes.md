# 00 - Escopo e Decisoes

## Objetivo

Configurar as EC2 criadas pelo Terraform para formar o cluster Docker Swarm
e expor workloads pelo ALB existente.

## Divisao de responsabilidades

```text
Terraform
  VPC, subnets, EC2, Security Groups, ALB, ACM listener, target group, EFS

Ansible
  Ubuntu, Docker, clientes EFS/NFS, Docker Swarm, Traefik, validacoes

Route 53
  Registros alias manuais para o ALB
```

## Topologia alvo

```text
Managers
  manager-1  -> inicializa o Swarm
  manager-2  -> manager adicional
  manager-3  -> manager adicional

Workers
  worker-1
  worker-2

Entrada publica
  Route 53 -> ALB HTTPS -> Traefik nos managers -> servicos Swarm
```

## Decisoes desta fase

- Usar SSH com uma chave dedicada, por exemplo `~/.ssh/swarm-lab`.
- Usar o usuario Ubuntu `ubuntu` e privilege escalation com `become`.
- Usar IP publico para conexao Ansible no primeiro desenho.
- Usar IP privado para comunicacao interna e advertise address do Swarm.
- Instalar Docker com tarefas idempotentes em todos os nodes.
- Inicializar Swarm apenas no `manager-1`.
- Recuperar tokens de join em runtime, sem grava-los no repositorio.
- Executar Traefik nos tres managers.
- Manter terminacao TLS no ALB; Traefik recebe HTTP interno.
- Nao usar Let's Encrypt nem `acme.json`.

## O que nao pertence ao Ansible desta fase

- Criar ou alterar recursos AWS de infraestrutura.
- Criar registros DNS.
- Criar RDS ou bancos de dados.
- Publicar Portainer, Gitea ou aplicacoes antes da validacao do Traefik.

## Sequencia planejada

```text
1. Terraform apply manual cria EC2/ALB/EFS
2. Output Terraform gera inventario Ansible
3. Ansible valida SSH e prepara Ubuntu
4. Ansible instala Docker e dependencias de storage
5. Ansible cria Swarm e adiciona nodes
6. Ansible implanta Traefik
7. ALB identifica targets saudaveis
8. DNS e HTTPS sao validados
9. Workload simples e publicado para teste fim a fim
```
