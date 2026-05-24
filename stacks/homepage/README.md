# Homepage

Stack Swarm que publica o dominio principal pelo Traefik e encaminha as
requisicoes a uma homepage hospedada em AWS Lambda Function URL.

## Fluxo

```text
https://carlosmoraesrodrigues.dev.br
  -> Route 53 Alias
  -> ALB HTTPS
  -> Traefik no Swarm
  -> homepage_nginx
  -> Lambda Function URL HTTPS
```

O browser permanece no dominio principal. O Nginx substitui o header `Host` e
habilita SNI para que a requisicao HTTPS ao endpoint Lambda seja aceita.

## Arquivos

- `docker-stack.yml`: servico Swarm, config Nginx e labels Traefik.
- `nginx/default.conf`: configuracao do proxy reverso HTTPS.
- `deploy.sh`: envia os arquivos ao primeiro manager e executa `docker stack deploy`.
- `status.sh`: consulta servicos e tarefas da stack no manager.
- `verify.sh`: verifica a resposta publica pelo dominio principal.
- `remove.sh`: remove somente a stack do Swarm.

## Pre-requisitos

- Terraform aplicado manualmente e outputs disponiveis em `infrastructure/terraform`.
- Ansible executado com Traefik ativo na rede overlay externa `traefik-public`.
- Alias DNS do dominio principal apontando para o ALB.
- Arquivo `.env` na raiz com `SSH_KEY` apontando para a chave privada com acesso ao primeiro manager.

## Deploy

A partir da raiz do repositorio:

```bash
./stacks/homepage/deploy.sh
./stacks/homepage/status.sh
./stacks/homepage/verify.sh
```

O script identifica o IP publico do `manager-1` usando o output Terraform e
envia a definicao para `/opt/carlos-swarm/stacks/homepage` antes do deploy.

Para substituir configuracoes locais sem editar os scripts:

```bash
MANAGER_HOST=<manager-public-ip> SSH_KEY=~/.ssh/swarm-lab ./stacks/homepage/deploy.sh
```

## Atualizacao do Nginx

Docker configs sao imutaveis no Swarm. Ao modificar
`nginx/default.conf`, altere tambem o sufixo do config em
`docker-stack.yml`, por exemplo de `homepage_nginx_proxy_v1` para
`homepage_nginx_proxy_v2`, antes de executar novamente `deploy.sh`.

## Remocao

```bash
./stacks/homepage/remove.sh
```

A remocao da stack nao altera DNS, ALB, Traefik ou a infraestrutura Terraform.
