# py-structure — Packaging · Modules · Imports · Naming

## Padrão
Layout `src/`: código em `src/<package>/`, instalado editable via Poetry. Módulos em `snake_case.py`, classes em `CapWords`, funções/variáveis em `snake_case`, constantes em `UPPER_SNAKE`. `__init__.py` de cada pacote declara a API pública (imports explícitos, opcionalmente `__all__`). `pyproject.toml` é a fonte única de metadados, deps e config de ferramentas.

## Como aplicar
- Novo módulo: `src/<package>/<feature>/<module>.py` — um conceito por módulo, sem "utils god-file"
- Exponha a API pública só via `__init__.py` (`from .service import Foo`); o resto é privado por convenção (`_prefixo`)
- Imports absolutos a partir do pacote raiz; ordene stdlib → terceiros → local (isort/flake8-import-order)
- Dependência nova entra em `pyproject.toml` via `poetry add` — nunca edite o lock à mão
- `__all__` quando o módulo é importado com wildcard por consumidores (raro; prefira explícito)
- Scripts/entrypoints declarados em `[tool.poetry.scripts]`, não soltos na raiz

## Evidência
> Template — substitua pelos paths reais após o discovery.
- `src/<package>/__init__.py` — exports explícitos da API pública
- `pyproject.toml` — `[tool.poetry]`, `[tool.poetry.dependencies]`, `[tool.poetry.scripts]`
- `src/<package>/<feature>/service.py` — um conceito por módulo

## Anti-padrões
- `utils.py`/`helpers.py` virando depósito de funções não relacionadas
- `from x import *` ou import relativo profundo (`from ...pkg import y`)
- Editar `poetry.lock`/versões à mão em vez de `poetry add`/`poetry update`

## Gaps / TBD
- Convenção de subpacote `v2/` vs versionamento por classe não definida (discovery)
- Critério público vs privado (`_prefixo` vs `__all__`) a confirmar no repo

## Coverage Matrix
| Camada | Tipo de teste | Rationale |
|---|---|---|
| módulo de lógica | unit | testar função/classe isolada com deps mockadas |
| `__init__` / API pública | unit | garantir que exports esperados existem |
| packaging (build) | integration | `poetry build` produz wheel importável |
