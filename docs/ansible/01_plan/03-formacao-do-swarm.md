# 03 - Formacao do Docker Swarm

## Objetivo

Inicializar o Swarm em `manager-1` e adicionar os quatro nodes restantes com
o papel correto.

## Enderecamento

O Ansible conecta via IP publico, mas o Swarm deve usar IPs privados da VPC:

```text
manager-1 private_ip -> advertise address e endpoint de join
```

Isso evita que a comunicacao interna do cluster dependa de IPs publicos.

## Ordem de execucao

```text
1. Verificar estado Swarm em todos os nodes.
2. Inicializar Swarm em manager-1, se ainda estiver inactive.
3. Obter token de join de manager em manager-1.
4. Adicionar manager-2 e manager-3.
5. Obter token de join de worker em manager-1.
6. Adicionar worker-1 e worker-2.
7. Validar nodes e quorum em manager-1.
```

## Comandos equivalentes

Inicializacao:

```bash
docker swarm init --advertise-addr <private_ip_manager_1>
```

Join:

```bash
docker swarm join --token <token_runtime> <private_ip_manager_1>:2377
```

Validacao:

```bash
docker node ls
docker info
```

## Regras de automacao

- Executar `swarm init` apenas se `manager-1` ainda nao fizer parte de um Swarm.
- Executar `swarm join` apenas se o node ainda estiver fora do Swarm.
- Buscar os tokens em runtime no manager inicial.
- Marcar tarefas que exibam token como `no_log: true`.
- Nao persistir tokens em arquivos do inventario ou no Git.
- Nao executar automaticamente `docker swarm leave --force` em nodes ja associados.

## Resultado esperado

```text
manager-1  manager  Leader
manager-2  manager  Reachable
manager-3  manager  Reachable
worker-1   worker
worker-2   worker
```

## Quorum

- Com tres managers, o Swarm tolera a indisponibilidade de um manager.
- Manutencoes futuras em managers devem ocorrer uma instancia por vez.
- Antes de alterar manager, validar `docker node ls` e manter dois managers
  disponiveis.
