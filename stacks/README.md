# Stacks

Workloads implantados no Docker Swarm depois das etapas de infraestrutura e
configuracao:

```text
Terraform -> Ansible -> Stacks
```

O Terraform cria recursos AWS e o Ansible prepara Docker Swarm e Traefik. As
stacks desta pasta publicam aplicacoes sem alterar a infraestrutura.

## Workloads

- [`homepage`](homepage/README.md): Nginx publicado no dominio principal e
  configurado como proxy reverso para a homepage externa.
