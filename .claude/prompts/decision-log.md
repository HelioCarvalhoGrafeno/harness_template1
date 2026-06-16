# Decision Log — quando e como registrar

## Quando registrar
Registre em [../../memory/docs/decisions.md](../../memory/docs/decisions.md) quando:
- Escolher entre 2+ abordagens com trade-off não-óbvio (ex.: novo módulo vs `v2/`).
- Introduzir/alterar um padrão que outros vão seguir (response shape, exception type, naming).
- Aceitar conscientemente uma dívida técnica ou desvio de convenção.
- Tomar decisão de schema/migration irreversível.

Não registre: mudanças triviais, bugfixes óbvios, o que o código já documenta.

## Formato (append-only — nunca editar entradas antigas)
```markdown
## YYYY-MM-DD — <título curto da decisão>
**Contexto:** o que motivou (1-3 linhas).
**Decisão:** o que foi decidido.
**Alternativas consideradas:** A (por que não), B (por que não).
**Consequências:** impacto, dívida assumida, o que monitorar.
**Refs:** path:linha · task `<id>` · PR #N
```

Newest entry vai no **fim** do arquivo. Headline correspondente entra em [../../memory/STATE.md](../../memory/STATE.md) > "Decisions taken".
