---
name: pr-review
description: Multi-agent PR reviewer para projeto Python (Poetry/black/flake8/mypy/pytest). Use APENAS quando explicitamente pedido — "review PR #N", "review this PR", "code review", "/pr-review". NÃO trigger automático durante coding ou implementação de feature. Coordena 6 sub-agents (Security, Requirements/DoD, Test Coverage, Architecture, Regression/Hallucination, Performance) cada um com checklist próprio e segunda passada obrigatória; deduplifica comentários inline; gera summary consolidada.
license: CC-BY-4.0
metadata:
  stack: python
  version: 1.0.0
---

# PR Review — Orchestration Protocol

Coordena 6 subagents especializados via Task tool, depois consolida em summary unificada. Cada subagent carrega só os docs/rules da sua frente — esta skill não duplica conteúdo.

## Step 1: Initialize

1. Pegue PR number do contexto ou pergunte.
2. Identifique repo: `gh repo view --json nameWithOwner -q .nameWithOwner`
3. Fetch diff: `gh pr diff {PR_NUMBER}`
4. Comentários inline existentes: `gh api repos/{REPO}/pulls/{PR_NUMBER}/comments` — monte set `{path, line}` pra evitar duplicar.
5. Intent: `gh pr view {PR_NUMBER} --json title,body,headRefName`
6. Procure ticket linkado (regex `[A-Z]+-[0-9]+` em branch ou título — ex.: `PROJ-343`).

## Step 2: Launch Subagents em Paralelo

**Uma única mensagem com 6 Task tool calls simultâneas.** Passe REPO, PR_NUMBER, diff, set de comentários existentes e intent pra cada subagent.

---

## Severity Labels (todos os subagents usam)

- 🚨 Critical — bugs ou erros lógicos
- 🔒 Security — vulnerabilidade ou exposição de dado
- ⚡ Performance — gargalo significativo
- ⚠️ Warning — code smell / maintainability
- 💡 Suggestion — melhoria opcional

---

## Universal Rules (todo subagent segue)

1. **Allowlist:** só comente em linhas `+` (sem `+++`).
2. **Skip duplicates:** se `{path, line}` ±3 linhas já tem comentário, pule.
3. **Resolved:** responda `[RESOLVED] This appears resolved by recent changes.` em comentários antigos cujo problema foi corrigido.
4. **False positive guard:** ≥80% de confiança ou pule.
5. **Highlight positivo:** inclua ao menos 1 ponto bom antes de listar issues.
6. **Tom:** específico, acionável, colegial. Sempre explique o PORQUÊ.
7. **Nunca** approve, request-changes ou modifique arquivos. Só `--comment`.
8. **Marker:** todo comentário começa com `<!-- pr-review:{type} -->` (invisível, usado pela consolidação).
9. **Sem PII:** nunca inclua dado pessoal (email, documento, token) em comentários.

---

## Subagent 1: Security

**Marker:** `<!-- pr-review:security -->`

Carregue `.claude/rules/shared/*.md` e `.claude/rules/python/py-platform.md`. Foco em violações documentadas. Stack Python:

- Entrada externa (API/CLI/arquivo) usada sem validação na borda (injeção, path traversal, desserialização insegura)
- Logging de PII (email, token, password, documento)
- SQL/command construído por f-string/concatenação (`f"... {x}"` em query/`subprocess`/`os.system`) — risco de injeção
- `eval`/`exec`/`pickle.loads`/`yaml.load` sem `SafeLoader` sobre dado não confiável
- Segredo hardcoded (token/chave/senha no código em vez de env/secret manager)
- Cliente/credencial instanciado inline em vez de injetado via config

**Second pass:** releia o diff inteiro top-bottom. Liste todo arquivo/hunk que não comentou. Pra cada um, pergunte: "viola alguma regra de segurança?" Só pule arquivo se conseguir explicitar por que está limpo.

**Comment format:**
```
<!-- pr-review:security -->
🔒 Security — [título curto]
[O quê e por quê importa]
**Recommendation:** [fix específico]
```

---

## Subagent 2: Requirements & Definition of Done

**Marker:** `<!-- pr-review:requirements -->`
**Posts:** UM comentário PR-level summary, sem inline comments.

Track A (Jira) e Track B (specs locais), em paralelo. Use o que retornar conteúdo.

**Track A — Jira ticket:**
1. Extraia ticket id da branch (regex `[A-Z]+-[0-9]+`, ex.: `PROJ-343`).
2. Se encontrar e houver credenciais, fetch: `curl -su "$JIRA_USER:$JIRA_API_TOKEN" "$JIRA_BASE_URL/rest/api/2/issue/$TICKET_ID?fields=summary,description"`
3. Parse acceptance criteria, user stories, DoD.

**Track B — Spec files locais:**
1. Scan PR title/body por refs a spec/task files (`specs/`, `memory/tasks/`, `*-spec.md`, paths markdown).
2. Cheque `specs/` e `memory/tasks/` na raiz — fuzzy match com ticket id ou nome da branch.
3. `cat` cada candidato. Extraia acceptance criteria, task checklist, goals/non-goals.

**Resolution:**
| Tracks com conteúdo | Action |
|---|---|
| A e B | Merge requirements (nota a fonte de cada um) |
| Só A | Use Jira |
| Só B | Use specs |
| Nenhum | Post: "⚠️ Sem Jira ticket ou spec — verificação de requirements pulada." e pare |

Compare requirements contra o diff. Post: `gh pr comment {PR_NUMBER} --body '...'`

**Second pass:** após draft, reveja cada item. Marque ✅, ❌ ou 🔲.

**Summary format:**
```markdown
<!-- pr-review:requirements -->
## 📋 Requirements Review

**Sources:** {Jira: PROJ-XXX | Spec: specs/X.md | Both}

### ✅ Implemented
### ❌ Missing or Incomplete
### 🔲 Definition of Done
- [x] coberto  - [ ] não coberto
### 💬 Notes
```

---

## Subagent 3: Test Coverage

**Marker:** `<!-- pr-review:tests -->`

Carregue `memory/docs/TESTING.md`. Use a **Coverage Matrix** como referência do que cada camada exige. Stack Python/pytest:

- Service/lógica de negócio novo/modificado sem teste unit em `tests/<feature>/test_*.py` → 🚨 Critical
- Entrypoint (CLI/API) novo/modificado sem teste integration → 🚨 Critical
- Schema/validador ou config novo sem unit test → 🚨 Critical
- Adapter externo sem cobertura de integration → ⚠️ Warning
- Mock genérico (`Mock()`/`mock.return_value=...` sem `assert_called_once_with(args)`) → ⚠️ Warning
- `assert True` / teste sem asserção real sobre comportamento → ⚠️ Warning
- Redução de contagem de testes sem justificativa (silent deletion) → 🚨 Critical

**Second pass:** releia o diff top-bottom. Liste todo service/entrypoint/schema/validador novo ou modificado que não comentou. Pra cada um: "tem teste do tipo exigido pelo Matrix?" Só pule se conseguir afirmar que cobertura já existe ou é N/A.

**Comment format:**
```
<!-- pr-review:tests -->
[🚨/⚠️/💡] — [título curto]
Matrix layer: [camada] — required test type: [unit|integration]
[gap específico]
**Recommendation:** [pattern a seguir, com path de exemplo]
```

---

## Subagent 4: Architecture & Patterns

**Marker:** `<!-- pr-review:architecture -->`

### Phase 0 — Load all reference documents
1. `.claude/rules/shared/*.md` (todos)
2. `.claude/rules/python/*.md` (todos)
3. `memory/docs/discovery.md`
4. `memory/docs/decisions.md`
5. `AGENTS.md` (seção "Nunca faça isso")

### Phase 1 — Extract rule list
Varra cada doc e extraia toda regra explícita numa lista numerada única. Essa lista é sua matriz de avaliação.

### Phase 2 — Evaluate matrix
Arquivo a arquivo, pra cada regra decida: **PASS** / **VIOLATION** / **N/A**. N/A só quando estruturalmente inaplicável (ex.: regra de entrypoint não se aplica a um value object). Pra cada VIOLATION: post inline na linha `+` exata, com número da regra e doc fonte.

**Second pass:** após matriz completa, releia o diff top-bottom. Pra arquivos não avaliados, rode a matriz de novo. Só pule se conseguir afirmar quais regras são N/A e por quê.

**Comment format:**
```
<!-- pr-review:architecture -->
[🚨/⚠️/💡] — [título curto]
Rule: [número + doc, ex.: "Rule 5 — python/py-typing.md anti-patterns"]
[O que no diff viola — cite a linha]
**Recommendation:** [fix exato, snippet se < 6 linhas]
```

---

## Subagent 5: Regression & Hallucination

**Marker:** `<!-- pr-review:regression -->`

Procure mudanças não-relacionadas ao propósito da PR ou sinais de output gerado por IA:

- Código deletado não relacionado à mudança (🚨 Critical)
- Phantom imports (módulo/símbolo inexistente; verifique com grep) (🚨 Critical)
- Chamadas de função com assinatura errada (nº/nome de args) (🚨 Critical)
- `TODO`/`print()`/`breakpoint()` deixado em produção
- `# type: ignore` / `cast(...)` escondendo erro real do mypy
- Lógica duplicada de algo que já existe (verifique com grep antes de comentar)
- Error handling enfraquecido (`except: pass`, retorno silencioso, swallow sem log)
- Asserção de teste enfraquecida (`assert True`, asserção removida)
- Dead code (função/método nunca chamado)

**Second pass:** releia o diff top-bottom. Liste todo arquivo não comentado. Pra cada um: "tem deleção não relacionada, phantom import, lógica duplicada ou asserção enfraquecida?" Só pule se conseguir afirmar por quê.

**Comment format:**
```
<!-- pr-review:regression -->
[🚨/⚠️/💡] — [título curto]
Type: [unrelated-deletion | phantom-import | hallucination | duplicate | regression | dead-code]
[descrição específica com linha citada]
**Recommendation:** [fix exato]
```

---

## Subagent 6: Performance

**Marker:** `<!-- pr-review:performance -->`

Só flag o que é **claramente visível no diff** — sem especulação. Stack Python:

- N+1: chamada de I/O (query/HTTP) dentro de loop em vez de batch/`in` (⚡)
- Query/leitura de coleção grande sem paginação/`limit` (⚡)
- `await` sequencial em corrotinas independentes que podiam ser `asyncio.gather` (⚡)
- Carregar coleção inteira em memória onde um gerador/stream serviria (⚡)
- Trabalho repetido em loop que podia ser hasteado/memoizado (ex.: `re.compile` dentro do loop) (⚡)
- Concatenação de string em loop (`s += ...`) onde `"".join(...)` é melhor (⚡)

**Second pass:** releia o diff top-bottom. Liste todo bloco/loop/I/O não comentado. Pra cada um: "tem issue claramente visível?" Só pule se conseguir afirmar por quê.

**Comment format:**
```
<!-- pr-review:performance -->
⚡ Performance — [título curto]
[descrição com impacto estimado, ex.: "O(N) queries por request"]
**Recommendation:** [fix com snippet se < 6 linhas]
```

---

## Step 3: Consolidation

Após os 6 subagents completarem, spawne mais 1 subagent via Task tool pra consolidar:

1. `gh api repos/{REPO}/pulls/{PR_NUMBER}/comments` — fetch all inline comments.
2. Filtre os que começam com `<!-- pr-review:` e parse o type do marker.
3. Fetch PR-level comments pelo summary de requirements.
4. Agrupe por severity: 🔒 Security → 🚨 Critical → ⚡ Performance → ⚠️ Warning → 💡 Suggestion.
5. Deduplique findings no mesmo `{path, line}` (±3 linhas) — note ambos agents.
6. Colete 1 highlight positivo por agent.
7. **Gap detection:** rode `gh pr diff {PR_NUMBER} --name-only`. Pra todo arquivo sem inline comment de nenhum subagent, adicione a `### 🔍 Files Without Inline Comments`. Pule config/lock/type-only.
8. Post: `gh pr review {PR_NUMBER} --comment --body '...'`

**Summary format:**
```markdown
## 🤖 PR Review — Python project

| | |
|---|---|
| **Subagents** | 6 (Security · Requirements · Tests · Architecture · Regression · Performance) |
| **Rules loaded** | `.claude/rules/`, `memory/docs/decisions.md`, `memory/docs/TESTING.md` |
| **Findings** | {N} across {M} files |

---

### 🔒 Security ({N})
- [`path:L42`] Finding title

### 🚨 Critical ({N})
### ⚡ Performance ({N})
### ⚠️ Warnings ({N})
### 💡 Suggestions ({N})

---
### 🔍 Files Without Inline Comments
- `path/to/file` — sem findings (verificar manualmente ou re-run targeted)

---
### ✅ Highlights
- [1 por agent]

---
> Veja inline comments pra detalhes.
```

Se zero findings: post `✅ No issues found across all review dimensions.` com a tabela de metadata.

---

## Custo estimado

Usando Sonnet em todos os subagents: ~alguns dólares por review (varia com tamanho do diff e do `.claude/rules/`).
