# Public Interfaces (Python)

Convenções de contrato das interfaces públicas deste repo (API HTTP, CLI, ou API de biblioteca). Detalhes em [../rules/python/py-platform.md](../rules/python/py-platform.md) e [../rules/python/py-typing.md](../rules/python/py-typing.md).

## Regras
- **Borda valida, núcleo confia:** valide entrada externa no entrypoint (schema/parser); o núcleo recebe tipos já validados.
- **Assinatura tipada:** toda função pública tem hints completos (params + retorno). Nada de `Any` como escape.
- **API pública explícita:** exponha só via `__init__.py` (`from .x import Foo`); resto é privado (`_prefixo`).
- **Erros como exceção, não valor:** sinalize falha com exceção de domínio (`errors.py`); a borda mapeia para HTTP/exit code.
- **Contrato estável:** mudança incompatível em assinatura/retorno pública → subpacote `v2/` ou deprecação documentada, não silenciosa.
- **Entrypoints declarados:** CLI/scripts em `[tool.poetry.scripts]`; rotas/handlers no módulo do framework adotado.

## Antes de fechar
- Entrada externa validada na borda? Assinatura pública tipada e checada por mypy?
- Erro sinalizado por exceção de domínio e mapeado na borda?
- Teste do entrypoint é **integration**; teste da lógica é **unit** — ver [../../memory/docs/TESTING.md](../../memory/docs/TESTING.md).
