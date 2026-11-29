#!/bin/bash
set -euo pipefail
if [[ $EUID -ne 0 ]]; then
  echo 'Execute este instalador com sudo.' >&2
  exit 1
fi
src=$(cd -- "$(dirname -- "$0")" && pwd)
helper=/usr/local/libexec/galaxybook-hibernate-recovery
save_unit=/etc/systemd/system/galaxybook-save-backlight.service
recover_unit=/etc/systemd/system/galaxybook-recover.service
for path in "$helper" "$save_unit" "$recover_unit"; do
  if [[ -e $path || -L $path ]]; then
    echo "O arquivo $path já existe; instalação cancelada para preservá-lo." >&2
    exit 1
  fi
done
echo 'Criando snapshot do sistema antes da instalação...'
snapper -c root create -p -d 'Antes da automação de recuperação após hibernação'
install -d -m 755 /usr/local/libexec
install -o root -g root -m 755 "$src/galaxybook-hibernate-recovery" "$helper"
install -o root -g root -m 644 "$src/galaxybook-save-backlight.service" "$save_unit"
install -o root -g root -m 644 "$src/galaxybook-recover.service" "$recover_unit"
systemd-analyze verify "$save_unit" "$recover_unit"
systemctl daemon-reload
systemctl enable galaxybook-save-backlight.service galaxybook-recover.service
echo 'Instalação concluída. Verifique após uma hibernação.'
echo 'Para desativar: sudo systemctl disable galaxybook-save-backlight.service galaxybook-recover.service'
