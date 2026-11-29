# Ristretto Frieren

Esta pasta publica as cores, o ícone e as duas imagens da tela de desbloqueio:

- `colors.toml`: paleta Ristretto.
- `icons.theme`: ícone Yaru-yellow.
- `preview-unlock.png`: miniatura no seletor de tela de desbloqueio (Plymouth).
- `unlock.png`: logo da tela de desbloqueio (Plymouth).

O tema instalado no meu Omarchy tem mais arquivos, que não estão aqui de propósito:

- `backgrounds/`: os fundos.
- `preview.png`: captura da área de trabalho de outra máquina, com as janelas abertas. Fica de fora por isso.

Para usar, copie a pasta para `~/.config/omarchy/themes/ristretto-frieren/`. Se quiser o visual completo, coloque também os seus fundos em `backgrounds/` e uma miniatura sua em `preview.png`.

## O que acontece sem cada arquivo (lido nos scripts do Omarchy)

Os caminhos são de `/usr/share/omarchy/bin`.

- **Sem `preview.png`:** o seletor de temas (`omarchy-theme-switcher`, função `find_preview`, linhas 23 a 42) usa o primeiro arquivo de `backgrounds/` em ordem alfabética, se a pasta existir. Sem `preview.png` e sem `backgrounds/`, `add_theme_preview` (linha 44) não cria link (a linha 50 sai antes), e o menu só lista o que tem link (`omarchy-theme-switcher`, linha 130, e `omarchy-menu-images`, linhas 140 a 145). Por isso o tema não deve aparecer no seletor. Conclusão pela leitura do código, não testada no seletor real.
- **Sem `preview-unlock.png`:** o tema não aparece no seletor de tela de desbloqueio. `omarchy-plymouth-list` só lista temas que têm esse arquivo (linha 10), e `omarchy-plymouth-switcher` monta o seletor a partir dessa lista.
- **Sem `unlock.png`:** se o tema for escolhido por `omarchy-plymouth-set-by-theme` (linha 53 passa `$theme_dir/unlock.png`), o `omarchy-plymouth-set` responde `Logo file not found` (linha 62) e para com código de saída 1 antes de qualquer `sudo` (o `sudo` começa na linha 84). O Plymouth atual não muda.
- **Aplicar o tema** (`omarchy-theme-set`) não depende desses arquivos: `preview.png` não aparece no script, e `unlock.png` só num comentário (linha 330).
