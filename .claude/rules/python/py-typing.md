# py-typing — Type Hints · Data Models · Validation

## Padrão
Toda assinatura pública é tipada e validada por mypy. Modelos de dados em `dataclasses` (domínio puro) ou no validador adotado pelo repo (Pydantic/attrs/marshmallow — confirme no discovery). Entrada externa (API/CLI/arquivo) é validada na borda; o núcleo trabalha com tipos já validados. Exceções de domínio em `errors.py`, derivando de uma base própria.

## Como aplicar
- Anote parâmetros e retorno de toda função/método público; `-> None` explícito quando não retorna
- `Optional[T]` (ou `T | None`) só quando `None` é valor válido — não como "esqueci de inicializar"
- Coleções: anote o conteúdo (`list[str]`, `dict[str, int]`), não `list`/`dict` cru
- Modelo de dados: `@dataclass(frozen=True)` para value objects imutáveis; validador do repo para entrada externa
- Valide na borda (parse, não checagem espalhada); converta dados crus em tipos do domínio uma vez
- `mypy src` faz parte do gate — zero erros antes de done; não silencie com `# type: ignore` sem motivo no comentário

## Evidência
> Template — substitua pelos paths reais após o discovery.
- `src/<package>/<feature>/models.py` — dataclasses/modelos do domínio
- `src/<package>/<feature>/schemas.py` — validação de entrada na borda
- `src/<package>/errors.py` — hierarquia de exceções de domínio

## Anti-padrões
- Função pública sem hints / retorno implícito não anotado
- `Any` como escape de tipagem real; `# type: ignore` sem justificativa no comentário
- Mutable default argument (`def f(x: list = [])`) — use `None` + sentinel
- Validação de entrada repetida em vários pontos em vez de uma vez na borda

## Gaps / TBD
- Biblioteca de validação (Pydantic vs attrs vs marshmallow vs dataclasses) a confirmar no discovery
- Nível de strict do mypy (`strict=true`?) a definir em `pyproject.toml`

## Coverage Matrix
| Camada | Tipo de teste | Rationale |
|---|---|---|
| model / value object | unit / none | `unit` se há validação/`__post_init__`; `none` se dataclass puro |
| schema / validador | unit | lógica de parsing/validação — casos válidos e inválidos |
| exceção de domínio | none | só hierarquia; coberta pelos testes que a disparam |
