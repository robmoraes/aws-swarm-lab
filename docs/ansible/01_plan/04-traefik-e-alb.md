# 04 - Traefik e Integracao com ALB

## Objetivo

Implantar Traefik no Swarm para receber trafego HTTP encaminhado pelo ALB e
rotear servicos por hostname.

## Fluxo esperado

```text
Route 53 Alias
  -> ALB HTTPS :443
  -> listener termina TLS com ACM
  -> target group HTTP :80
  -> Traefik nos managers
  -> servico Swarm conforme regra Host
```

## Modelo de execucao do Traefik

- Implantar Traefik como stack Docker Swarm.
- Executar uma replica por manager usando `mode: global` com constraint de
  manager.
- Publicar a porta `80` nos managers para trafego recebido do ALB.
- Usar publicacao em modo `host` para que o ALB atinja a instancia que
  realmente executa o Traefik.
- Montar acesso ao Docker socket somente no servico Traefik e apenas nos
  managers.
- Nao expor dashboard publicamente na primeira etapa.

## TLS

- O certificado publico permanece no ACM.
- O listener `443` do ALB termina TLS.
- O ALB encaminha HTTP interno para Traefik.
- Traefik nao deve habilitar Let's Encrypt nem criar `acme.json`.

## Health check do ALB

Configuracao implementada:

- O target group Terraform usa health check em `/ping`.
- O stack Traefik habilita o endpoint `ping` na entrypoint interna atendida pelo ALB.
- Isso evita que um `404` de uma rota de aplicacao seja interpretado como
  falha de saude do proxy.

Configuracao conceitual esperada:

```text
ALB target group health check
  protocol: HTTP
  port: traffic-port
  path: /ping
  matcher: 200-399

Traefik
  entrypoint web: :80
  ping habilitado na entrypoint web
```

## Workload de validacao

Depois de Traefik saudavel, publicar um servico simples com regra de host,
por exemplo:

```text
hello.example.com
```

O objetivo e validar:

- wildcard DNS
- TLS terminado no ALB
- target group healthy
- roteamento Host no Traefik
- execucao de servico dentro do Swarm

## Validacoes

```bash
docker stack services traefik
docker service ps traefik_traefik
curl -I https://hello.example.com
```

No console/CLI AWS:

- Confirmar que os tres targets managers ficam `healthy`.
