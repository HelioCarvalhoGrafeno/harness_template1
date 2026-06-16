# Testing — Python project (template)

> Coverage Matrix + Gate Commands + Parallelism. Consultado por `task-spec.md` e pelo skill `pr-review`.
> Regere via /setup-context-engineering quando stack/test framework mudar.

## Test Coverage Matrix

| Camada                     | Required tests | Quando "none" é aceitável                                  |
|----------------------------|----------------|-------------------------------------------------------------|
| service / lógica de negócio| unit           | nunca (mock das deps via fixtures; testar lógica + erros)   |
| entrypoint (CLI / API)     | integration    | nunca (wiring + parsing + mapeamento exceção→saída)         |
| schema / validador         | unit           | nunca (parsing/validação — casos válidos e inválidos)       |
| model / value object       | unit / none    | `none` se dataclass puro; `unit` se há `__post_init__`/lógica |
| adapter (db/http/cache)    | integration    | quando não há conexão real envolvida (tudo mockado → unit)  |
| migration (se houver ORM)  | integration    | quando trivial e coberta por teste de schema                |
| config / Settings          | unit           | nunca (parsing de env, defaults, validação)                 |
| exceção de domínio         | none           | sempre (só hierarquia; coberta por quem a dispara)          |
| `__init__` / API pública   | unit           | quando exports são triviais e cobertos indiretamente        |

**Regra:** quando uma task cria/modifica uma camada acima, a task **DEVE** incluir o teste do tipo correspondente (campo `Tests:` do task-spec). "Tested in another task" não é justificativa válida.

> **TBD (humano):** confirme no repo alvo quais camadas existem e ajuste a Matrix (gap registrado em `discovery.md`).

## Gate Check Commands

| Gate      | Comando                                              | Use case                              |
|-----------|------------------------------------------------------|---------------------------------------|
| quick     | `poetry run pytest tests/<arquivo>`                  | Per-task — uma camada / um arquivo    |
| quick-k   | `poetry run pytest -k "<expr>"`                      | Filtra por nome/keyword               |
| full      | `poetry run pytest`                                  | Phase / Pre-PR                        |
| build     | `poetry build`                                       | Pre-release                           |
| format    | `poetry run black --check .`                         | Sempre antes de Done (use `black .` para corrigir) |
| lint      | `poetry run flake8`                                  | Sempre antes de Done                  |
| typecheck | `poetry run mypy src`                                | Sempre antes de Done                  |

Substitua `<arquivo>` no quick gate pelo path real ao montar o comando da task.

## Parallelism Assessment

| Test type     | Parallel-safe? | Pré-requisito                                       |
|---------------|----------------|-----------------------------------------------------|
| unit          | Yes            | sem shared state (fixtures isoladas, sem I/O)       |
| integration   | Conditional    | requer recurso isolado por worker (DB/tmp separado) — ver `pytest-xdist` |
| e2e           | No (default)   | serviços compartilhados (HTTP, fila) — sequencial   |

> Nota: rode em paralelo com `pytest -n auto` (pytest-xdist) só quando os testes forem parallel-safe. Quando uma task é marcada `[P]`, o teste correspondente **DEVE** ser parallel-safe; caso contrário remova `[P]`.

## Anti-patterns documentados

- **Silent test deletion** — task que reduz contagem de testes sem justificativa. O campo `Test count: N` no task-spec previne isso.
- **Generic mocks** — `Mock()` retornando qualquer coisa sem `assert_called_once_with(args)` mascara regressões. Asserte argumentos.
- **Test deferral** — adiar o teste de uma camada que o Matrix exige para "outra task" viola a co-localização do task-spec.
- **`assert True` / smoke vazio** — teste sem asserção real sobre comportamento não conta como cobertura.
