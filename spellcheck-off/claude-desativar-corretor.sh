#!/usr/bin/env bash
# Desativa a verificação ortográfica do Claude desktop app.
# Fecha o app, edita ~/.config/Claude/Preferences (com backup) e reabre o app.
# Roda desanexado do terminal, então funciona mesmo se o terminal morrer junto com o Claude.
# Log: ~/.cache/claude-desativar-corretor.log
#
# Desfazer: feche o Claude e rode
#   cp ~/.config/Claude/Preferences.bak ~/.config/Claude/Preferences

set -u
LOG="$HOME/.cache/claude-desativar-corretor.log"

# Re-executa a si mesmo em nova sessão para sobreviver ao fechamento do Claude
if [[ "${_DETACHED:-}" != 1 ]]; then
  mkdir -p "$(dirname "$LOG")"
  _DETACHED=1 setsid -f "$0" "$@" >"$LOG" 2>&1 </dev/null
  echo "Rodando em segundo plano. O Claude vai fechar e reabrir sozinho."
  echo "Log: $LOG"
  exit 0
fi

CFG="$HOME/.config/Claude"
PREFS="$CFG/Preferences"
PATTERN='/usr/lib/claude-desktop/claude-desktop'
msg() { echo "[$(date +%T)] $*"; command -v notify-send >/dev/null && notify-send "Corretor do Claude" "$*"; }

msg "Fechando o Claude..."
pkill -TERM -f "$PATTERN"
for _ in $(seq 1 20); do
  pgrep -f "$PATTERN" >/dev/null || break
  sleep 1
done
if pgrep -f "$PATTERN" >/dev/null; then
  echo "Ainda aberto após 20s, forçando..."
  pkill -KILL -f "$PATTERN"
  sleep 2
fi

if [[ ! -f "$PREFS" ]]; then
  msg "ERRO: $PREFS não encontrado. Nada alterado."
else
  cp "$PREFS" "$PREFS.bak"
  if python3 - "$PREFS" <<'EOF'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d.setdefault('browser', {})['enable_spellchecking'] = False
d.setdefault('spellcheck', {})['dictionaries'] = []
json.dump(d, open(p, 'w'))
EOF
  then
    msg "Corretor desativado (backup em Preferences.bak). Reabrindo o Claude..."
  else
    cp "$PREFS.bak" "$PREFS"
    msg "ERRO ao editar Preferences; original restaurado. Reabrindo o Claude..."
  fi
fi

setsid -f claude-desktop >/dev/null 2>&1 </dev/null
echo "Pronto."
