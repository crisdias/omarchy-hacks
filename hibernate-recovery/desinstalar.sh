#!/bin/bash
# Remove o que instalar.sh instalou: desativa as duas units, apaga o helper e as
# units e recarrega o systemd. Pode rodar mais de uma vez; o que já não existe é
# ignorado. Cópias <arquivo>.bak deixadas por instalar.sh --atualizar ficam.
#
# Uso: sudo ./desinstalar.sh
set -euo pipefail
if [[ $# -gt 0 ]]; then
  echo 'Uso: sudo ./desinstalar.sh' >&2
  [[ $1 == -h || $1 == --help ]] && exit 0
  exit 1
fi
if [[ $EUID -ne 0 ]]; then
  echo 'Execute este desinstalador com sudo.' >&2
  exit 1
fi
helper=/usr/local/libexec/galaxybook-hibernate-recovery
save_unit=/etc/systemd/system/galaxybook-save-backlight.service
recover_unit=/etc/systemd/system/galaxybook-recover.service
for unit in galaxybook-save-backlight.service galaxybook-recover.service; do
  systemctl disable "$unit" 2>/dev/null || echo "A unit $unit não estava instalada; nada a desativar."
done
for path in "$helper" "$save_unit" "$recover_unit"; do
  if [[ -e $path || -L $path ]]; then
    rm -f -- "$path"
    echo "Removido: $path"
  fi
done
systemctl daemon-reload
echo 'Desinstalação concluída.'
