# State — Python project (template)

> Memória funcional entre sessões. Edite quando mudar de estado.
> Para histórico completo de decisões arquiteturais, ver `memory/docs/decisions.md`.

## Snapshot atual
**Última atualização:** 2026-06-16
**Fase do projeto:** template — ainda não especializado num repo real

## Decisions taken (headlines)
- _(vazio — popular conforme decisões forem registradas; full em `memory/docs/decisions.md`)_

## Active blockers
- [ ] _(nenhum registrado — adicionar com owner, impact, ETA)_

## Deferred ideas
- _(vazio)_

## Lessons learned
- **Este é um template genérico Python** — rode /setup-context-engineering no repo alvo para substituir os defaults (`src/<package>`, paths de evidência, Coverage Matrix) por fatos reais.
- **Gate de Done:** `black --check` + `flake8` + `mypy src` + teste da camada tocada, sempre.
- _(popular com insights do repo real — ex.: lib de validação adotada, formato de log, framework de DI)_

## Preferences
- Modelo preferido para tarefas leves: haiku (triagem, validação, handoff)
- Modelo preferido para tarefas pesadas: opus (research, design, implementação complexa)
- Convenções de PR: a definir (base branch, padrão de branch por ticket, commit style)
- Sempre rodar `poetry run black --check . && poetry run flake8 && poetry run mypy src` antes de done

## Open todos (não-bloqueantes)
- [ ] Especializar `discovery.md`/rules/`TESTING.md` contra o repo Python real (substituir placeholders `<package>`)
- [ ] Confirmar lib de validação (Pydantic/attrs/marshmallow/dataclasses) e nível strict do mypy
- [ ] Popular Lessons learned e Decisions taken com histórico real do projeto
