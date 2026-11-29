#!/usr/bin/env bash
set -euo pipefail

driver=/sys/bus/pci/drivers/sof-audio-pci-intel-tgl
device=0000:00:1f.3

if [[ ! -e "$driver/$device" ]]; then
  echo "Dispositivo $device não está associado ao driver esperado; nada alterado." >&2
  exit 1
fi

echo 'Criando snapshot antes do teste do driver...'
sudo snapper -c root create -d 'Antes do teste de recuperação do áudio após hibernação'

restart_audio() {
  systemctl --user start pipewire.socket pipewire-pulse.socket pipewire.service pipewire-pulse.service wireplumber.service || true
}
trap restart_audio EXIT
echo 'Parando temporariamente os serviços de áudio...'
systemctl --user stop wireplumber.service pipewire-pulse.service pipewire.service pipewire-pulse.socket pipewire.socket
echo 'Reinicializando o driver de áudio; isso pode demorar...'
if ! printf '%s' "$device" | sudo tee "$driver/unbind" >/dev/null; then
  echo 'Falha ao desconectar o driver; verifique o journal.' >&2
  exit 1
fi
if ! printf '%s' "$device" | sudo tee "$driver/bind" >/dev/null; then
  echo 'Falha ao reconectar o driver. Reinicie o notebook para recuperar o áudio.' >&2
  exit 1
fi
echo 'Driver reconectado. Reiniciando serviços de áudio...'
restart_audio
trap - EXIT
echo 'Teste agora o som nos alto-falantes.'
