# Discovery — TEMPLATE (preencher no repo alvo)

> Snapshot dos padrões observados. Frozen in time.
> Este é o **template Python genérico**. Rode /setup-context-engineering no repo real para substituir os defaults abaixo por evidências concretas.

## Classificação
- **project_kind:** a definir (plataforma | serviço/API | app | biblioteca)
- **dominant_side:** n/a (back/lib-only por padrão)
- **maturity:** a definir (greenfield | brownfield + nº de commits)
- **stack:** Python 3.11+ · Poetry · black · flake8 · mypy · pytest
- **hooks_stack:** python
- **Comandos:** format=`black .` · lint=`flake8` · typecheck=`mypy src` · test_full=`pytest` · build=`poetry build`

## Padrões por frente

### shared — arch + naming + config + testing (confidence: template)
- **Padrão:** layout `src/<package>/`, subpacotes por feature (`service.py`/`models.py`/`schemas.py`), config única (`config.py`), testes em `tests/` espelhando `src/` com marks pytest.
- **Evidência:** `src/<package>/__init__.py`, `tests/conftest.py`, `pyproject.toml` — _substituir por paths reais_
- **Anti-padrões:** imports relativos profundos; `os.getenv` espalhado; teste sem assert real
- **Gaps:** critério de `v2/`; cobertura por camada a confirmar
- **Rule completa:** [.claude/rules/shared/shared.md](../../.claude/rules/shared/shared.md)

### py-structure — packaging + modules + imports + naming (confidence: template)
- **Padrão:** layout `src/`, módulos `snake_case`, API pública via `__init__.py`, `pyproject.toml` como fonte única; deps via `poetry add`.
- **Evidência:** `pyproject.toml`, `src/<package>/__init__.py` — _substituir_
- **Anti-padrões:** `utils.py` god-file; `import *`; editar lock à mão
- **Rule completa:** [.claude/rules/python/py-structure.md](../../.claude/rules/python/py-structure.md)

### py-typing — type hints + data models + validation (confidence: template)
- **Padrão:** assinaturas públicas tipadas (mypy gate); dataclasses para domínio; validação na borda; exceções em `errors.py`.
- **Evidência:** `src/<package>/<feature>/models.py`, `schemas.py`, `errors.py` — _substituir_
- **Anti-padrões:** função sem hints; `Any`/`type: ignore` sem motivo; mutable default arg
- **Rule completa:** [.claude/rules/python/py-typing.md](../../.claude/rules/python/py-typing.md)

### py-platform — logging + config + errors + DI (confidence: template)
- **Padrão:** `logging.getLogger(__name__)` por módulo; config única injetada; deps injetadas via construtor; borda mapeia exceção→saída.
- **Evidência:** `src/<package>/config.py`, `<feature>/service.py`, `errors.py` — _substituir_
- **Anti-padrões:** `print()`; `except Exception: pass`; cliente instanciado inline; PII em log
- **Rule completa:** [.claude/rules/python/py-platform.md](../../.claude/rules/python/py-platform.md)

## Contradições e resolução
- _(preencher quando duas frentes propuserem tipos de teste conflitantes para a mesma camada)_

## Task types derivados
- `feature` — novo módulo/endpoint/comando → lógica (unit) + entrypoint (integration)
- `model/schema` — novo modelo ou validação → unit
- `util/validator` — regra reutilizável → unit
- `fix` — correção pontual; teste do tipo da camada tocada
