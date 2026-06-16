#!/usr/bin/env bash
# Valida setup gerado por /setup-context-engineering v2
# Uso: bash .claude/scripts/validate-setup.sh

set -uo pipefail
ERRORS=0
WARNINGS=0

fail() { echo "FAIL: $1"; ERRORS=$((ERRORS+1)); }
warn() { echo "WARN: $1"; WARNINGS=$((WARNINGS+1)); }
ok()   { echo "OK:   $1"; }

# --- Core obrigatórios ---
for f in "memory/docs/discovery.md" "AGENTS.md" "CLAUDE.md" "memory/docs/decisions.md" "memory/docs/TESTING.md" "memory/STATE.md" "specs/template.md"; do
  [ -f "$f" ] && ok "$f existe" || fail "$f não existe"
done

# --- AGENTS.md mínimo ---
for section in "Contexto por Tipo de Tarefa" "Nunca faça isso" "Stack" "Comandos" "Memory"; do
  grep -q "$section" AGENTS.md 2>/dev/null && ok "AGENTS.md tem seção '$section'" || fail "AGENTS.md não tem '$section'"
done

# --- CLAUDE.md é shim ---
grep -q "@AGENTS.md" CLAUDE.md 2>/dev/null && ok "CLAUDE.md é shim com @AGENTS.md" || warn "CLAUDE.md não importa AGENTS.md via @"

# --- 'Nunca faça isso' deve ter ≥ 3 itens com paths ---
count=$(grep -c "src/\|app/\|lib/\|package/" AGENTS.md 2>/dev/null || echo 0)
[ "$count" -ge 3 ] && ok "AGENTS.md tem $count itens com paths" || fail "'Nunca faça isso' tem menos de 3 itens com paths"

# --- TESTING.md tem Coverage Matrix + Gate Commands ---
for section in "Coverage Matrix" "Gate Check Commands" "Parallelism"; do
  grep -q "$section" memory/docs/TESTING.md 2>/dev/null && ok "TESTING.md tem '$section'" || fail "TESTING.md não tem '$section'"
done

# --- STATE.md tem seções funcionais ---
for section in "Snapshot atual" "Active blockers" "Decisions taken"; do
  grep -q "$section" memory/STATE.md 2>/dev/null && ok "STATE.md tem '$section'" || warn "STATE.md não tem '$section'"
done

# --- Rules: máx 40 linhas e devem ter Evidência ---
find .claude/rules -name "*.md" 2>/dev/null | while read -r f; do
  lines=$(wc -l < "$f")
  [ "$lines" -le 40 ] && ok "$f tem $lines linhas (≤40)" || fail "$f tem $lines linhas (max 40)"
  grep -qi "evidência\|evidence\|src/\|app/\|package/" "$f" || warn "$f pode não ter evidência com path"
done

# --- Prompts: máx 50 linhas ---
find .claude/prompts -name "*.md" 2>/dev/null | while read -r f; do
  lines=$(wc -l < "$f")
  [ "$lines" -le 50 ] && ok "$f tem $lines linhas (≤50)" || fail "$f tem $lines linhas (max 50)"
done

# --- Hooks ---
if [ -d ".claude/hooks" ]; then
  for h in "mark-edit-pending.sh" "stop-lint.sh" "pre-push-test.sh"; do
    if [ -f ".claude/hooks/$h" ]; then
      [ -x ".claude/hooks/$h" ] && ok "$h é executável" || fail "$h existe mas não é executável (chmod +x)"
    fi
  done
fi

# --- Skill pr-review ---
if [ -d ".claude/skills/pr-review" ]; then
  [ -f ".claude/skills/pr-review/SKILL.md" ] && ok "pr-review/SKILL.md existe" || fail "pr-review/SKILL.md não existe"
  grep -q "^name:" .claude/skills/pr-review/SKILL.md 2>/dev/null && ok "SKILL.md tem frontmatter name" || fail "SKILL.md sem frontmatter"
fi

# --- Paths citados em rules devem existir ---
grep -rh "src/\|app/\|lib/\|package/" .claude/rules/ 2>/dev/null | grep -oE '(src|app|lib|package)/[^: )]+\.[a-z]+' | sort -u | while read -r p; do
  [ -f "$p" ] || warn "path citado em rule não existe: $p"
done

echo ""
RULES=$(find .claude/rules -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
PROMPTS=$(find .claude/prompts -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
HOOKS=$(find .claude/hooks -name '*.sh' 2>/dev/null | wc -l | tr -d ' ')
SKILLS=$(find .claude/skills -name 'SKILL.md' 2>/dev/null | wc -l | tr -d ' ')

echo "Inventário: $RULES rules · $PROMPTS prompts · $HOOKS hooks · $SKILLS skills"
echo ""

if [ "$ERRORS" -eq 0 ]; then
  echo "✓ Setup válido ($WARNINGS warnings)"
  exit 0
else
  echo "✗ $ERRORS erro(s) — $WARNINGS warnings"
  exit 1
fi
