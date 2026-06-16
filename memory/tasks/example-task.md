# EXAMPLE-001: Adicionar serviço `get_widget_by_id` com erro tipado

> **EXAMPLE — delete or replace when starting real work.**
> Demonstra o template v2 sobre o padrão mais comum: lógica de serviço (unit) + entrypoint (integration) + exceção de domínio.

## Estado de Execução
**Status:** TODO
**Blockers:** —
**Unblocks:** —
**Track:** —
**Priority:** P2

---

## What
Expor `get_widget_by_id(widget_id)` no serviço, levantando `WidgetNotFound` quando ausente, e ligar ao entrypoint.

## Where
- `src/<package>/widget/service.py` — novo método `get_widget_by_id` (assinatura tipada)
- `src/<package>/errors.py` — exceção `WidgetNotFound(DomainError)`
- `src/<package>/widget/entrypoint.py` — mapeia `WidgetNotFound` → 404 / exit code
- `tests/widget/test_service.py` — unit (repo mockado: caso encontrado + `WidgetNotFound`)
- `tests/widget/test_entrypoint.py` — integration (wiring + mapeamento de erro)

## Reuses
- `src/<package>/errors.py` — base `DomainError`; não crie hierarquia paralela
- `logging.getLogger(__name__)` — pattern de logger por módulo (ver `py-platform.md`)
- Injeção do repo via construtor — não instancie cliente inline (ver `config-and-dependencies.md`)

## Requirement
Liga a `specs/widget/spec.md` criterion (exemplo — substituir por ticket PROJ-XXX real).

## Tests
unit (service) + integration (entrypoint)

Justificativa: Coverage Matrix em `memory/docs/TESTING.md` exige unit para lógica de serviço e integration para entrypoint.

## Gate
quick
```bash
poetry run pytest tests/widget
```

## Done when
- [ ] `get_widget_by_id` retorna o widget e levanta `WidgetNotFound` quando ausente
- [ ] Entrypoint mapeia `WidgetNotFound` para 404 / exit code, com log sem PII
- [ ] Gate check passes: `poetry run pytest tests/widget` exit code 0
- [ ] Test count: novos testes passam, nenhum removido silenciosamente
- [ ] Format+lint+typecheck zero erros (`poetry run black --check . && poetry run flake8 && poetry run mypy src`)

## Verify
```bash
poetry run pytest tests/widget -v
```
Expected output: testes do service e entrypoint verdes, incluindo o caso `WidgetNotFound`.

## Decisions to log
Se o mapeamento exceção→resposta divergir do padrão da borda, registrar em `memory/docs/decisions.md`.

## Pre-commit checklist
- [ ] `git diff --name-only` — só arquivos de `widget` + `errors.py` alterados?
- [ ] Nenhuma função removida com callers (`grep -rn`)?
- [ ] Mocks do repo granulares (`assert_called_once_with`), não genéricos?
