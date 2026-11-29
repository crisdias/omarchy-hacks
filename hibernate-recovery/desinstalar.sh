#!/bin/bash
# Remove o que instalar.sh instalou: desativa as duas units, apaga o helper e as
# units e recarrega o systemd. Pode rodar mais de uma vez; o que já não existe é
# ignorado. Cópias <arquivo>.bak deixadas por instalar.sh --atualizar ficam, assim
# como /etc/default/galaxybook-hibernate-recovery, se existir.
#
# Uso: sudo ./desinstalar.sh
set -euo pipefail
uso='Uso: sudo ./desinstalar.sh'
if [[ $# -gt 0 ]]; then
  if [[ $1 == -h || $1 == --help ]]; then
    echo "$uso"
    exit 0
  fi
  echo "$uso" >&2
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
  if [[ -e /etc/systemd/system/$unit || -L /etc/systemd/system/$unit ]]; then
    systemctl disable "$unit"
  else
    echo "A unit $unit não estava instalada; nada a desativar."
  fi
done
for path in "$helper" "$save_unit" "$recover_unit"; do
  if [[ -e $path || -L $path ]]; then
    rm -f -- "$path"
    echo "Removido: $path"
  fi
done
systemctl daemon-reload
echo 'Desinstalação concluída.'
if [[ -e /etc/default/galaxybook-hibernate-recovery ]]; then
  echo 'O arquivo /etc/default/galaxybook-hibernate-recovery foi mantido; apague-o à mão se não for reinstalar.'
fi
