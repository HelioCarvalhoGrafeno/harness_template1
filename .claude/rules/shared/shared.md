# Shared — Arch + Naming + Config + Testing

## Padrão
Projeto Python com layout `src/` (`src/<package>/`). Pacote principal organizado por subpacotes de feature, cada um com `service.py`, `models.py`, `schemas.py`, `__init__.py`. Config centralizada (`config.py`), exceções de domínio (`errors.py`). `pyproject.toml` concentra Poetry + config de black/flake8/mypy/pytest. Testes em `tests/` espelhando `src/`, com `test_*.py` e fixtures `conftest.py`; unit/integration/e2e separados por marks pytest.

## Como aplicar
- Subpacote de feature: `src/<package>/<feature>/{service,models,schemas}.py` + `__init__.py` com exports explícitos
- Imports internos **absolutos** (`from <package>.x import Y`); evite relativos profundos (`from ...a import b`)
- Versioning de API quebrada via subpacote `v2/` — não via sufixo na classe/função base
- Testes em `tests/<feature>/test_*.py`; fixtures compartilhadas em `tests/conftest.py`
- Config lida de env via uma única camada (`config.py`/Settings) — nunca `os.getenv` espalhado
- black define formatação (não discuta estilo manual); flake8 + mypy são gate
- `pyproject.toml` é fonte única de versão, deps e config de ferramentas

## Evidência
> Template — substitua pelos paths reais após o discovery do repo alvo.
- `src/<package>/__init__.py` — API pública do pacote (exports explícitos)
- `tests/conftest.py` — fixtures compartilhadas; `tests/<feature>/test_*.py` espelha `src/`
- `pyproject.toml` — `[tool.black]`, `[tool.flake8]`/`[tool.mypy]`, `[tool.pytest.ini_options]`

## Anti-padrões
- Imports relativos profundos (`..`/`...`) atravessando subpacotes — quebra refactor e legibilidade
- `os.getenv(...)` disperso pelo código em vez de uma camada de config única
- Test sem assert real (`assert True` / smoke vazio) ou nome duplicado no mesmo módulo

## Gaps / TBD
- Critério para criar `v2/` vs evoluir o módulo existente não está definido (preencher no discovery)
- Convenção de cobertura por camada a confirmar contra a Coverage Matrix real do repo

## Coverage Matrix (camadas observadas)
| Camada | Tipo de teste | Rationale |
|---|---|---|
| service / lógica | unit | mock de deps (repo/cliente) via fixtures, sem I/O real |
| schema / model | unit / none | `unit` se há validação/lógica; `none` se dataclass puro |
| entrypoint (CLI/API) | integration | exercita wiring + parsing; mock das deps externas |
| adapter (db/http/cache) | integration | depende de conexão real ou container de teste |
