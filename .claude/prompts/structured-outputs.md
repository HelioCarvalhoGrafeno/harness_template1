# Structured Outputs

Sub-agents devem retornar **apenas** JSON conforme o schema da sua tarefa. Sem prosa fora do JSON.

## ExploreResult
```json
{
  "schema": "ExploreResult",
  "found": ["path:linha — o que é"],
  "patterns": ["padrão observado"],
  "gaps": ["ambiguidade ou contradição"],
  "recommendation": "1-2 frases"
}
```

## ImplementResult
```json
{
  "schema": "ImplementResult",
  "created": ["path"],
  "modified": ["path"],
  "pending": ["o que falta / ação manual"],
  "lint_passed": true,
  "notes": "resumo enxuto"
}
```

## InvestigateResult
```json
{
  "schema": "InvestigateResult",
  "symptom": "...",
  "root_cause": "...",
  "affected_files": ["path:linha"],
  "fix": "...",
  "risk": "low|medium|high"
}
```

Regra: nunca trafegar conteúdo grande pelo contexto principal — delegue a sub-agent que retorna só o schema.
