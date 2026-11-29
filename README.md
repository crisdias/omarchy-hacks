# omarchy-hacks

Pequenos hacks, ajustes e personalizações do meu [Omarchy](https://omarchy.org) (Arch Linux + Hyprland) num Samsung Galaxy Book (950XEE). Cada pasta é independente: copie o que servir para você.

Os scripts assumem o layout padrão do Omarchy (`~/.local/bin`, `~/.config/hypr/*.lua`, `~/.config/omarchy/`). Os comentários estão em português.

## Claude Code

| Pasta | O que faz |
| --- | --- |
| [`claude-code/model-corner`](claude-code/model-corner) | Mod do Claude Code CLI que mostra o modelo em uso no canto superior direito, em cinza discreto que segue o tema claro/escuro. Atualiza em até 2 s depois de um `/model`. Só aparece no layout fullscreen do terminal. |

Para instalar o mod, digite no prompt de uma sessão do Claude Code no terminal:

```
/plugin install model-corner --marketplace crisdias/omarchy-hacks
```

Responda `y` para adicionar o marketplace e escolha o escopo (o de usuário vem primeiro). Pelo shell:

```
claude plugin install model-corner --marketplace crisdias/omarchy-hacks
```

## Hardware (Galaxy Book)

| Pasta | O que faz |
| --- | --- |
| [`keyboard-backlight-keepalive`](keyboard-backlight-keepalive) | Serviço de usuário que reaplica o nível do backlight do teclado a cada 3 s, anulando o auto-off do firmware Samsung em ambiente claro. Respeita nível 0 e a tela de bloqueio. |
| [`hibernate-recovery`](hibernate-recovery) | Units systemd que salvam o brilho do teclado antes de hibernar e, na volta, recarregam o driver `samsung_galaxybook` e reconectam o áudio SOF (alto-falantes mudos após hibernação). Instale com `sudo ./instalar.sh` (cria snapshot snapper antes). O usuário da sessão de áudio vem de `GALAXYBOOK_USER` (padrão: o de uid 1000). |
| [`xkb-brcris`](xkb-brcris) | Layout ABNT2 com AltGr + `-` = — e AltGr + `.` = … (Shift dá – e ·). Copie para `~/.config/xkb/symbols/` e use `kb_layout = "brcris"` (ver `hyprland/input.lua`). |

## Desktop (Hyprland / Omarchy)

| Pasta | O que faz |
| --- | --- |
| [`hyprland`](hyprland) | Trechos de config: Alt+Tab por ordem de uso no workspace atual, SUPER+Z maximiza, SUPER+. emojis, SUPER+V histórico do clipboard, SUPER+D mostra o desktop, toque de 3 dedos = play/pause, gestos de 3 e 4 dedos, regras de janela e cantos arredondados. |
| [`show-desktop`](show-desktop) | Mostra o desktop indo para um workspace vazio e volta ao de origem com o layout intacto (`toggle`, `hide`, `restore`). |
| [`window-overview`](window-overview) | Visão das janelas do workspace atual em Quickshell, com miniaturas ao vivo e ícones; clique foca a janela. Fica em `~/.local/share/helpdesk-window-overview/shell.qml`. |
| [`work-layout`](work-layout) | Monta meu layout de trabalho em tiles no workspace 1: Edge à esquerda, Claude Desktop e um terminal (em `$CRIS_WORK_DIR`) empilhados à direita. |
| [`workspace-restorer-tiles`](workspace-restorer-tiles) | Complemento para o plugin Workspace Restorer: reconstrói arranjos dwindle (lado a lado, ou esquerda + duas à direita) depois que os apps abrem. Tem testes (`python -m pytest`). |
| [`bar-indicators`](bar-indicators) | Indicadores de CPU/memória e de disco para a barra do Omarchy, mais um sino que abre o histórico de notificações. Trechos do `shell.json` em `shell.json.snippet`. |
| [`omarchy-plugins/crisdias.lock-indicator`](omarchy-plugins/crisdias.lock-indicator) | Fork do indicador de Caps Lock de Mero J. (MIT): letras C e N na barra e um bipe diferente para cada lock. Os sons são gerados por `sounds/generate.py`. |
| [`wallpaper-random`](wallpaper-random) | Sorteia um fundo de uma pasta a cada login e a cada troca de tema. O script vai em `~/.local/bin/`; copie o conteúdo de `hooks/` para `~/.config/omarchy/hooks/`, mantendo as subpastas `post-boot.d` e `theme-set.d`. |
| [`themes/ristretto-frieren`](themes/ristretto-frieren) | Cores do tema Ristretto com o ícone Yaru-yellow, para usar com fundos próprios (os fundos não estão aqui). |

## Aplicativos

| Pasta | O que faz |
| --- | --- |
| [`spellcheck-off`](spellcheck-off) | Desativa a verificação ortográfica do Claude Desktop e do ChatGPT desktop editando o `Preferences` do Electron (com backup). |
| [`nautilus-copy-as-path`](nautilus-copy-as-path) | Item "Copy as Path" no menu do Nautilus que copia os caminhos selecionados, entre aspas. Vai em `~/.local/share/nautilus-python/extensions/` (precisa do `python-nautilus`). |
| [`kps`](kps) | Roda um comando PowerShell numa máquina Windows via SSH no WSL dela (`KPS_HOST`, `KPS_DIR`). |

Para o Edge não mostrar o aviso "Restore pages" depois de um reboot, acrescente `--hide-crash-restore-bubble` em `~/.config/microsoft-edge-stable-flags.conf`.

## Licença

MIT, exceto `omarchy-plugins/crisdias.lock-indicator`, que mantém a licença MIT original de Mero J.
