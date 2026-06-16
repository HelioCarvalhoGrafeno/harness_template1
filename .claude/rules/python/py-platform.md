# py-platform — Logging · Config · Errors · Wiring/DI

## Padrão
Logging via `logging.getLogger(__name__)` por módulo (nunca `print`). Configuração lida de env numa camada única (`config.py`/Settings), injetada onde precisa — não `os.getenv` espalhado. Dependências (clientes, repos, sessões) recebidas por parâmetro/construtor (injeção explícita), não instanciadas no meio da lógica. Erros tratados com exceções específicas do domínio (`errors.py`); a borda (entrypoint) converte em código de saída / resposta HTTP.

## Como aplicar
- Logger por módulo: `logger = logging.getLogger(__name__)` no topo; configuração de handlers só no entrypoint
- Log de erro em catch: `logger.exception("<contexto>: %s", err)` antes de relançar/converter — nunca engula
- Sem PII no log: jamais logue email, token, senha, documento ou outro dado pessoal
- Config: uma classe/objeto Settings lê env uma vez; passe-a às dependências, não leia env no meio do código
- DI explícita: injete cliente/repo/sessão via construtor ou parâmetro; facilita mock no teste
- Erros: capture exceção específica (não `Exception` genérico); a borda mapeia exceção → resposta/exit code

## Evidência
> Template — substitua pelos paths reais após o discovery.
- `src/<package>/config.py` — leitura única de env (Settings)
- `src/<package>/<feature>/service.py` — `logging.getLogger(__name__)` + deps injetadas
- `src/<package>/errors.py` — exceções de domínio; entrypoint mapeia para saída

## Anti-padrões
- `print()` em código de produção; configurar logging fora do entrypoint
- `except Exception: pass` ou catch que engole sem logar/relançar
- Instanciar cliente/conexão dentro da lógica (`Client()` inline) em vez de injetar
- `os.getenv` disperso; PII em mensagens de log

## Gaps / TBD
- Formato de log (texto vs JSON estruturado) e transporte a definir no discovery
- Framework de DI (manual vs `dependency-injector`/Provide) a confirmar no repo

## Coverage Matrix
| Camada | Tipo de teste | Rationale |
|---|---|---|
| service (com deps) | unit | injeta mocks das deps; testa lógica e tratamento de erro |
| config / Settings | unit | parsing de env, defaults e validação |
| entrypoint (CLI/API) | integration | wiring real + mapeamento exceção→saída |
| adapter externo | integration | conexão real ou container de teste |
