# Logging (Python)

Convenção de logging deste repo. Detalhes em [../rules/python/py-platform.md](../rules/python/py-platform.md).

## Regras
- **Logger por módulo:** `logger = logging.getLogger(__name__)` no topo do módulo — nunca `print()` em produção.
- **Configuração só na borda:** handlers/formatters/level são montados uma vez no entrypoint (`logging.config.dictConfig` ou setup central), não em cada módulo.
- **Erro em catch:** `logger.exception("<contexto>: %s", err)` (inclui traceback) antes de relançar/converter.
- **Lazy formatting:** `logger.info("x=%s", x)` — não `logger.info(f"x={x}")` (evita custo quando o level está desligado).
- **Sem PII:** nunca logue email, token, senha, documento ou outro dado pessoal.
- **Nível certo:** `debug` para diagnóstico, `info` para marcos, `warning`/`error` para problemas; não use `error` para fluxo normal.

## Antes de fechar
- Erros logados no catch (com `exception`) antes de relançar?
- Nenhum dado pessoal na mensagem de log? Nenhum `print()` deixado?
- Teste de lógica que loga é **unit** (capture com `caplog`) — ver [../../memory/docs/TESTING.md](../../memory/docs/TESTING.md).
