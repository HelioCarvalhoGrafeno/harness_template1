# Task Spec Template (v2)

Toda task não-trivial começa com uma spec em `memory/tasks/<id>.md` antes da implementação. Critério "verificável" = existe comando/teste/observação que prova "feito"; verbos vagos ("melhorar", "refatorar") não valem. Padrões em [../rules/](../rules/).

````markdown
# <ID>: <título imperativo>

## Estado de Execução
**Status:** TODO | IN_PROGRESS | DONE | BLOCKED · **Blockers:** <IDs ou —> · **Unblocks:** <IDs ou —> · **Track:** <ou —> · **Priority:** P0 | P1 | P2

## What
1 frase — o deliverable concreto.

## Where
- `src/<package>/<feature>/service.py` — [motivo] · `tests/<feature>/test_service.py` — [o que testar]

## Reuses
- `src/<package>/helpers/x.py` — pattern já estabelecido (token-saver: cite sempre o que existe e deve ser referenciado).

## Requirement
Liga a um critério verificável em `specs/<feature>/spec.md` ou ticket (ex.: PROJ-XXX criterion 3).

## Tests
unit | integration | e2e | none — justificativa via `memory/docs/TESTING.md` (Coverage Matrix).

## Gate
quick | full | build — comando exato do `TESTING.md`:
```bash
<comando determinístico>
```

## Done when
- [ ] [outcome verificável 1]
- [ ] Gate check passes: `<comando>` exit code 0
- [ ] Test count: N tests pass (no silent deletions)
- [ ] Format+lint+typecheck zero erros (`poetry run black --check . && poetry run flake8 && poetry run mypy src`)

## Verify
```bash
<comando que prova que funciona>
```
Expected output: <o que deve aparecer>

## Decisions to log
Algo que vira entrada em `memory/docs/decisions.md`?

## Pre-commit checklist
- [ ] `git diff --name-only` tudo no escopo · funções removidas com zero callers (`grep -rn`) · mocks granulares (`assert_called_once_with`)
````
