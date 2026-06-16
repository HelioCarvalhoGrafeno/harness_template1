# Config & Dependencies (Python)

Convenção de configuração e injeção de dependências deste repo. Detalhes em [../rules/python/py-platform.md](../rules/python/py-platform.md).

## Regras
- **Config única:** uma camada Settings (`config.py`) lê env **uma vez**; passe-a às deps. Nunca `os.getenv` espalhado pelo código.
- **Injeção explícita:** clientes, repositórios e sessões chegam via construtor/parâmetro — não `Client()` instanciado no meio da lógica.
- **Default seguro:** config sem default sensível deve falhar cedo (na carga), não no meio de um request.
- **Dependência nova:** `poetry add <pkg>` (runtime) ou `poetry add --group dev <pkg>` (dev) — nunca edite `pyproject.toml`/lock à mão.
- **Borda monta, núcleo recebe:** o entrypoint cria as dependências concretas e injeta; o núcleo depende de abstração/protocolo, facilitando mock.

## Antes de fechar
- Dependência nova é injetada (não instanciada com `()` inline) e mockável no teste?
- Nenhum `os.getenv` novo fora da camada de config?
- Deps de runtime vs dev separadas corretamente no `pyproject.toml`?

> Gap conhecido: framework de DI (manual vs `dependency-injector`) não está fixado — siga o padrão do módulo vizinho.
