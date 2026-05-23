# 05 - Validacao e Operacao

## Objetivo

Confirmar que hosts, cluster, entrada publica e procedimentos de manutencao
estao corretos antes de implantar workloads reais.

## Checklist de validacao

### Hosts

- SSH usa exclusivamente a chave dedicada configurada localmente, por exemplo `~/.ssh/swarm-lab`.
- Todos os hosts respondem ao Ansible.
- Docker esta instalado e ativo em cinco nodes.
- O usuario `ubuntu` consegue operar Docker conforme a estrategia definida.

### Swarm

- `manager-1` esta como leader.
- `manager-2` e `manager-3` estao reachable.
- `worker-1` e `worker-2` estao ativos.
- Overlay network pode ser criada e utilizada por servico de teste.

### Traefik e ALB

- Traefik executa nos tres managers.
- Target group do ALB apresenta os tres managers como healthy.
- Requisicoes HTTPS chegam via dominio raiz ou wildcard.
- O certificado apresentado cobre `*.example.com`, substituido pelo dominio real configurado.
- Traefik roteia por `Host` para o workload de validacao.

### Storage

- Cliente EFS instalado nos nodes que precisarem dele.
- Montagem e permissoes sao validadas antes de publicar workload persistente.
- Bancos de dados nao armazenam dados primarios em EFS.

## Comandos operacionais previstos

```bash
ansible all -m ping
ansible all -b -m shell -a "systemctl is-active docker"
ansible managers[0] -b -m shell -a "docker node ls"
```

No manager leader:

```bash
docker node ls
docker service ls
docker stack ls
docker service ps <service>
```

## Reexecucao

- O playbook principal deve poder ser executado novamente sem refazer o
  Swarm nem expor tokens.
- Mudancas de Traefik devem ser aplicadas por atualizacao da stack.
- Mudancas que removam managers ou substituam nodes devem ser tratadas como
  operacao controlada, nao como execucao comum.

## Evolucoes posteriores

- Portainer CE para administracao.
- Gitea e pipeline de deploy de stacks.
- RDS externo e regra de acesso pelo Security Group dos nodes.
- Montagens EFS por workload.
- Migracao de SSH publico para SSM ou VPN.
