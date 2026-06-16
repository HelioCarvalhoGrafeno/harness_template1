# Error Handling (Python)

Convenções de erro deste repo. Detalhes em [../rules/python/py-platform.md](../rules/python/py-platform.md).

## Regras
- **Exceção específica, nunca genérica:** capture `except ValueError`/`except MyDomainError`, nunca `except Exception:` solto (e jamais `except:` nu).
- **Nunca engula:** `except ...: pass` ou retorno silencioso esconde regressão. Logue (`logger.exception`) e relance ou converta.
- **Exceções de domínio:** defina em `errors.py` derivando de uma base própria; o núcleo levanta, a **borda** (entrypoint) mapeia para HTTP/exit code.
- **Semântica correta:** input inválido → erro de validação (4xx/`ValueError`); recurso ausente → `NotFound`/404; falha de infra → erro de infra (5xx).
- **Concorrência:** em código async, agregue com `await asyncio.gather(*tasks)` e trate exceções — não dispare corrotinas sem await (fire-and-forget silencioso).
- **Sem PII em log:** nunca logue email, token, senha, documento ou outro dado pessoal.

## Antes de fechar
- O tipo de exceção bate com a semântica (validação vs not-found vs infra)?
- Há log no catch (sem vazar PII) antes de relançar/converter?
- Nenhum `except` genérico/nu nem corrotina sem `await`/`gather`?

> Confirme no discovery se há um handler de erro centralizado na borda (middleware/exception handler) ou se cada entrypoint mapeia o seu.
