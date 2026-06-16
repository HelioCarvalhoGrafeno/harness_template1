# CLAUDE.md — Python project (shim)

@AGENTS.md

---

## Específico do Claude Code

- **Orchestrator pattern:** o main agent coordena, sub-agents executam. Use `Agent` com `subagent_type=Explore` para mapear o codebase antes de implementar.
- **Plan mode:** use ao planejar features novas. Sub-agents devem retornar JSON estrito seguindo schemas em [.claude/prompts/structured-outputs.md](.claude/prompts/structured-outputs.md).
- **Output volumoso:** nunca processar diretamente no main agent — delegar para sub-agente que retorna apenas o schema esperado.

> Tudo o mais (stack, comportamento, contexto por tipo, rules, prompts, memory, comandos) é herdado via `@AGENTS.md`.
