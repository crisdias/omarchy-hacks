#!/usr/bin/env bash
# Desativa a verificação ortográfica do Claude desktop app.
# Fecha o app, edita ~/.config/Claude/Preferences (com backup) e reabre o app.
# Roda desanexado do terminal, então funciona mesmo se o terminal morrer junto com o Claude.
# Log: ~/.cache/claude-desativar-corretor.log
#
# Desfazer: feche o Claude e copie o backup mais antigo de volta
#   cp "$(ls ~/.config/Claude/Preferences.bak-corretor-* | head -n1)" ~/.config/Claude/Preferences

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
  # Backup datado (uma execução repetida não apaga o backup do original) e
  # gravação por arquivo temporário + rename: se falhar, o Preferences fica como estava.
  if BACKUP=$(mktemp "$PREFS.bak-corretor-$(date +%Y%m%d-%H%M%S)-XXXXXX") &&
     { cp -p "$PREFS" "$BACKUP" || { rm -f -- "$BACKUP"; false; }; } && python3 - "$PREFS" <<'EOF'
import json, os, sys, tempfile
p = sys.argv[1]
with open(p, encoding='utf-8') as f:
    d = json.load(f)
d.setdefault('browser', {})['enable_spellchecking'] = False
d.setdefault('spellcheck', {})['dictionaries'] = []
fd, tmp = tempfile.mkstemp(prefix='.Preferences-', dir=os.path.dirname(p))
try:
    os.fchmod(fd, os.stat(p).st_mode & 0o777)
    with os.fdopen(fd, 'w', encoding='utf-8') as f:
        json.dump(d, f, ensure_ascii=False, separators=(',', ':'))
    os.replace(tmp, p)
except BaseException:
    if os.path.exists(tmp):
        os.unlink(tmp)
    raise
EOF
  then
    msg "Corretor desativado (backup em $(basename "$BACKUP")). Reabrindo o Claude..."
  else
    msg "ERRO ao editar Preferences; nada foi alterado. Reabrindo o Claude..."
  fi
fi

setsid -f claude-desktop >/dev/null 2>&1 </dev/null
echo "Pronto."
