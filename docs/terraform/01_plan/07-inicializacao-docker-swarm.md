# 07 - Inicializacao do Docker Swarm

Este passo cria o cluster Docker Swarm.

## Objetivo

Inicializar o Swarm no primeiro manager e adicionar os demais nos com o papel correto.

## Ordem

1. Inicializar Swarm em `manager-1`.
2. Obter token de join para managers.
3. Adicionar `manager-2` e `manager-3`.
4. Obter token de join para workers.
5. Adicionar `worker-1` e `worker-2`.
6. Validar quorum e estado dos nos.

## Comandos conceituais

No primeiro manager:

```bash
docker swarm init --advertise-addr <ip-do-manager-1>
docker swarm join-token manager
docker swarm join-token worker
```

Nos demais managers e workers:

```bash
docker swarm join --token <token> <ip-do-manager-1>:2377
```

Na implementacao final, esses passos devem ser automatizados com Ansible.

## Validacoes

No manager:

```bash
docker node ls
docker info
```

Resultado esperado:

- 5 nos visiveis
- 3 managers
- 2 workers
- Managers com quorum ativo

## Observacao sobre quorum

Com 3 managers, o cluster tolera a perda de 1 manager.

Se 2 managers ficarem indisponiveis, o Swarm perde quorum de gerenciamento.
