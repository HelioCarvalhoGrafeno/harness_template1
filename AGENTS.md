# AGENTS.md — Python project (harness template)

> Template genérico/multi-propósito para **plataforma, apps e libs em Python**. Não amarra web framework.
> Especialize via `/setup-context-engineering` num repo real: troque `<package>`/paths pelas evidências do discovery.

## Stack & Domínio
Python 3.11+ · gerenciado por **Poetry**. Format **black**, lint **flake8**, typecheck **mypy**, testes **pytest**. Layout `src/` (`src/<package>/`). Domínio: a definir por discovery (plataforma / serviço / app / biblioteca). Substitua este parágrafo pelos fatos do repo alvo.

## Comportamento Obrigatório
1. Antes de implementar uma task não-trivial, leia `memory/tasks/` (template em [.claude/prompts/task-spec.md](.claude/prompts/task-spec.md)) e crie/atualize a spec da task.
2. Identifique o **tipo de task** (ver "Contexto por Tipo de Tarefa") e carregue as rules correspondentes.
3. **Antes de declarar done:** rode `poetry run black --check .`, `poetry run flake8`, `poetry run mypy src` — zero erros. Rode o teste da camada tocada (ver [memory/docs/TESTING.md](memory/docs/TESTING.md)).
4. Registre decisões arquiteturais em [memory/docs/decisions.md](memory/docs/decisions.md) (append-only) e atualize [memory/STATE.md](memory/STATE.md) quando mudar de estado.
5. Reuse o que existe — cite o pattern/arquivo de referência antes de criar algo novo.

## Contexto por Tipo de Tarefa
- **Task Python** → [.claude/rules/shared/shared.md](.claude/rules/shared/shared.md) + [.claude/rules/python/py-structure.md](.claude/rules/python/py-structure.md) + [.claude/rules/python/py-typing.md](.claude/rules/python/py-typing.md) + [.claude/rules/python/py-platform.md](.claude/rules/python/py-platform.md)
  + [.claude/prompts/public-interfaces.md](.claude/prompts/public-interfaces.md) + [.claude/prompts/error-handling.md](.claude/prompts/error-handling.md) + [.claude/prompts/logging.md](.claude/prompts/logging.md) + [.claude/prompts/config-and-dependencies.md](.claude/prompts/config-and-dependencies.md) + [.claude/prompts/structured-outputs.md](.claude/prompts/structured-outputs.md) + [.claude/prompts/task-spec.md](.claude/prompts/task-spec.md)

## Nunca faça isso
- **Função/método público sem type hints** — toda assinatura exportada é tipada (mypy a valida). Ref: `src/<package>/service.py`
- **`except:` ou `except Exception: pass`** — engole erro silenciosamente; capture a exceção específica e relogue/relance. Ref: `src/<package>/service.py`
- **Mutable default argument (`def f(x=[])` / `={}`)** — estado compartilhado entre chamadas; use `None` + sentinel. Ref: `src/<package>/utils.py`
- **`print()` para log em código de produção** — use `logging.getLogger(__name__)`. Ref: `src/<package>/__init__.py`
- **`from module import *`** — polui namespace e quebra mypy/flake8; importe nomes explícitos. Ref: `src/<package>/api.py`
- **Criar util num terceiro diretório** — se já há `helpers/`/`utils/`, reuse; não some um novo local. Ref: `src/<package>/helpers/`

## Estrutura
```
src/<package>/            # pacote principal: módulos, subpacotes por feature
  <feature>/              # subpacote de feature: service.py, models.py, schemas.py, __init__.py
  helpers/  validators/   # utils e validação compartilhados (cuidado com duplicidade)
  config.py  errors.py    # configuração e exceções de domínio
  __init__.py             # API pública do pacote (exports explícitos)
tests/                    # test_*.py espelhando src/ — unit, integration, e2e (marks pytest)
pyproject.toml            # poetry + config de black/flake8/mypy/pytest
```
Imports internos sempre absolutos a partir de `<package>` (sem relativos profundos `..`).

## Comandos
```bash
poetry install                       # instala deps + projeto editable
poetry run black .                   # format (use --check no gate)
poetry run flake8                    # lint
poetry run mypy src                  # typecheck
poetry run pytest                    # suite completa
poetry run pytest tests/<arquivo>    # teste rápido por arquivo (quick gate)
poetry run pytest -k "<expr>"        # filtra por nome/keyword
poetry build                         # empacota (sdist + wheel)
```

## Memory & Specs
- [memory/docs/discovery.md](memory/docs/discovery.md) — snapshot dos padrões (frozen in time)
- [memory/docs/decisions.md](memory/docs/decisions.md) — log append-only de decisões arquiteturais
- [memory/STATE.md](memory/STATE.md) — memória funcional entre sessões
- [memory/docs/TESTING.md](memory/docs/TESTING.md) — Coverage Matrix + Gate Commands + Parallelism
- [memory/tasks/](memory/tasks/) — specs de tasks atômicas (template: [.claude/prompts/task-spec.md](.claude/prompts/task-spec.md))
- [specs/template.md](specs/template.md) — template de feature spec

## Skills locais
- [.claude/skills/pr-review/SKILL.md](.claude/skills/pr-review/SKILL.md) — code review multi-agent (6 sub-agents: Security, Requirements, Tests, Architecture, Regression, Performance). Use apenas quando explicitamente pedido.
