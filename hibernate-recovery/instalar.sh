#!/bin/bash
# Instala o helper e as duas units de recuperação após hibernação.
#
# Uso:
#   sudo ./instalar.sh             instala; cancela se algum destino já existe
#   sudo ./instalar.sh --atualizar sobrescreve os destinos; antes guarda <arquivo>.bak
#                                  de cada um que exista e seja diferente do repositório
#
# Para remover: sudo ./desinstalar.sh
set -euo pipefail
uso='Uso: sudo ./instalar.sh [--atualizar]'
atualizar=0
case "${1:-}" in
  '') ;;
  --atualizar) atualizar=1 ;;
  -h|--help) echo "$uso"; exit 0 ;;
  *) echo "$uso" >&2; exit 1 ;;
esac
if [[ $# -gt 1 ]]; then
  echo "$uso" >&2
  exit 1
fi
if [[ $EUID -ne 0 ]]; then
  echo 'Execute este instalador com sudo.' >&2
  exit 1
fi
src=$(cd -- "$(dirname -- "$0")" && pwd)
helper=/usr/local/libexec/galaxybook-hibernate-recovery
save_unit=/etc/systemd/system/galaxybook-save-backlight.service
recover_unit=/etc/systemd/system/galaxybook-recover.service
if [[ $atualizar -eq 0 ]]; then
  for path in "$helper" "$save_unit" "$recover_unit"; do
    if [[ -e $path || -L $path ]]; then
      echo "O arquivo $path já existe; instalação cancelada para preservá-lo." >&2
      echo 'Para sobrescrever (com backup .bak): sudo ./instalar.sh --atualizar' >&2
      exit 1
    fi
  done
fi
echo 'Criando snapshot do sistema antes da instalação...'
snapper -c root create -p -d 'Antes da automação de recuperação após hibernação'
if [[ $atualizar -eq 1 ]]; then
  for pair in "galaxybook-hibernate-recovery:$helper" \
              "galaxybook-save-backlight.service:$save_unit" \
              "galaxybook-recover.service:$recover_unit"; do
    origem=$src/${pair%%:*}
    path=${pair#*:}
    if [[ -e $path || -L $path ]] && ! cmp -s "$origem" "$path"; then
      cp -a --remove-destination -- "$path" "$path.bak"
      echo "Cópia do arquivo anterior em $path.bak"
    fi
  done
fi
install -d -m 755 /usr/local/libexec
install -o root -g root -m 755 "$src/galaxybook-hibernate-recovery" "$helper"
install -o root -g root -m 644 "$src/galaxybook-save-backlight.service" "$save_unit"
install -o root -g root -m 644 "$src/galaxybook-recover.service" "$recover_unit"
systemd-analyze verify "$save_unit" "$recover_unit"
systemctl daemon-reload
systemctl enable galaxybook-save-backlight.service galaxybook-recover.service
echo 'Instalação concluída. Verifique após uma hibernação.'
echo 'Para desativar: sudo systemctl disable galaxybook-save-backlight.service galaxybook-recover.service'
echo 'Para remover: sudo ./desinstalar.sh'
