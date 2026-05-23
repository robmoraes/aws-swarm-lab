# 08 - DNS, Publicacao e Workloads

Este passo trata da publicacao de servicos depois que o cluster estiver funcional.

## DNS

DNS nao e necessario para criar o cluster, mas faz parte da publicacao publica dos workloads.

O desenho definido usa wildcard DNS apontando para o ALB:

```text
*.example.com -> ALB
```

Com isso, novos servicos como `wiki.example.com` nao exigem um novo certificado nem necessariamente um novo registro DNS individual.

Decisao definida:

- Configurar o dominio real em `terraform.tfvars`; a documentacao usa `example.com`.
- Criar wildcard DNS para `*.example.com`.
- Apontar o wildcard para o ALB.
- Se usar Route 53, gerenciar o registro via Terraform.
- Se o dominio ficar em outro provedor, documentar o apontamento ou delegar uma zona/subzona para Route 53.

## IP publico

Com ALB, o DNS publico aponta para o DNS name do ALB.

Decisao definida:

- Nao usar EIP nos managers como ponto de entrada publico.
- Nao apontar DNS publico diretamente para managers.
- Usar o ALB como unico ponto de entrada publico dos workloads.

Os managers podem manter IP publico dinamico apenas para acesso administrativo inicial via SSH. Em uma evolucao futura com SSM ou VPN, isso tambem pode ser removido.

## Reverse proxy

Para publicar multiplos servicos, usar um reverse proxy dentro do Swarm.

Decisao definida:

- Usar Traefik.
- Rodar Traefik nos 3 managers.
- Usar constraints para manter o Traefik nos managers.
- O Traefik faz roteamento por `Host`.
- O Traefik nao gerencia certificados publicos.

Traefik continua sendo uma boa opcao para portfolio porque integra bem com Docker labels e permite deploy dinamico de servicos.

## Workload inicial sugerido

Publicar um workload simples para validar:

- Servico web estatico
- API pequena
- Dashboard de exemplo
- Portainer Community Edition para administracao do cluster
- Gitea para repositorios, automacoes e apoio ao processo de CI/CD

Portainer CE e Gitea nao fazem parte da infraestrutura base obrigatoria, mas sao workloads importantes para a direcao operacional do projeto.

Direcao desejada:

- Implantar Portainer CE cedo para reduzir operacao manual.
- Implantar Gitea no cluster para hospedar repositorios e apoiar automacoes.
- Evoluir para um fluxo de CI/CD que publique stacks no Swarm.
- Tratar SSH como excecao apos a automacao estar madura.

## Dados persistentes

Decisao definida:

- Usar EFS para arquivos compartilhados de workloads.
- Usar RDS manual/externo para bancos de dados.
- Evitar bancos persistentes rodando dentro do Swarm.
- Nao usar EFS como backend principal de banco de dados.

Exemplos:

- BookStack: banco no RDS e arquivos/anexos conforme necessidade do workload.
- Gitea: banco no RDS e repositorios/artefatos em storage adequado, avaliando EFS quando fizer sentido.
- Portainer CE: dados persistentes devem ser avaliados conforme o modo de implantacao escolhido.

O endpoint e as credenciais do RDS devem ser tratados como configuracao externa dos workloads, preferencialmente via secrets/variaveis seguras no processo de deploy.

## TLS

Para HTTPS:

- Usar certificado wildcard publico no ACM.
- Associar o certificado ao listener HTTPS `443` do ALB.
- O ALB termina TLS.
- O trafego do ALB para o Traefik pode ser HTTP interno inicialmente.
- O Traefik nao deve usar Let's Encrypt nem `acme.json`.

O certificado deve existir antes da publicacao dos workloads. Como ele e wildcard, novos subdominios sao cobertos automaticamente.
