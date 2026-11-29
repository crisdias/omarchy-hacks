#!/usr/bin/env bash
set -euo pipefail

profile="$HOME/.config/Codex/Default"

if pgrep -f '^/usr/lib/chatgpt/ChatGPT( |$)' >/dev/null; then
  echo 'Feche completamente o ChatGPT antes de executar este comando.' >&2
  exit 1
fi

if [[ ! -f "$profile/Preferences" ]]; then
  echo "Arquivo de preferências não encontrado: $profile/Preferences" >&2
  exit 1
fi

python3 - "$profile" <<'PY'
import datetime
import json
import os
import shutil
import sys
import tempfile
from pathlib import Path

base = Path(sys.argv[1])
# Perfil padrão mais todas as partições (ex.: codex-mcp-app-sandbox%3Ashared).
paths = [base / 'Preferences'] + sorted(base.glob('Partitions/*/Preferences'))
paths = [p for p in paths if p.is_file()]
documents = [(p, json.loads(p.read_text(encoding='utf-8'))) for p in paths]
stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
for path, prefs in documents:
    backup = path.with_name(path.name + '.bak-corretor-' + stamp)
    shutil.copy2(path, backup)
    prefs.setdefault('browser', {})['enable_spellchecking'] = False
    prefs.setdefault('spellcheck', {})['dictionaries'] = []
    fd, temp = tempfile.mkstemp(prefix='.Preferences-', dir=path.parent)
    try:
        os.fchmod(fd, path.stat().st_mode & 0o777)
        with os.fdopen(fd, 'w', encoding='utf-8') as f:
            json.dump(prefs, f, ensure_ascii=False, separators=(',', ':'))
        os.replace(temp, path)
    except BaseException:
        if os.path.exists(temp):
            os.unlink(temp)
        raise
    print(f'Ajustado: {path}\nBackup: {backup}')
PY
echo 'Abra o ChatGPT novamente para testar a alteração.'
