# Ristretto Frieren

Esta pasta publica só as cores e o ícone do tema:

- `colors.toml`: paleta Ristretto.
- `icons.theme`: ícone Yaru-yellow.

O tema instalado no meu Omarchy tem mais arquivos, que não estão aqui de propósito:

- `backgrounds/`: os fundos.
- `preview.png`: miniatura no seletor de temas. Mostra um dos fundos.
- `preview-unlock.png`: miniatura no seletor de tela de desbloqueio (Plymouth).
- `unlock.png`: logo da tela de desbloqueio (Plymouth).

Para usar, copie a pasta para `~/.config/omarchy/themes/ristretto-frieren/`. Se quiser o visual completo, coloque também os seus fundos em `backgrounds/` e os três PNG por cima.

## O que acontece sem os PNG (lido nos scripts do Omarchy, não testado num sistema real)

Os caminhos são de `/usr/share/omarchy/bin`.

- **Sem `preview.png`:** o seletor de temas (`omarchy-theme-switcher`, função `find_preview`, linhas 23 a 41) usa o primeiro arquivo de `backgrounds/` em ordem alfabética, se a pasta existir. Sem `preview.png` e sem `backgrounds/`, o tema fica sem miniatura (função `add_theme_preview`, linha 44, não cria link quando não acha imagem). Não verificado se o menu ainda mostra o nome do tema nesse caso.
- **Sem `preview-unlock.png`:** o tema não aparece no seletor de tela de desbloqueio. `omarchy-plymouth-list` só lista temas que têm esse arquivo (linha 10), e `omarchy-plymouth-switcher` monta o seletor a partir dessa lista.
- **Sem `unlock.png`:** se o tema for escolhido por `omarchy-plymouth-set-by-theme` (linha 53 passa `$theme_dir/unlock.png`), o `omarchy-plymouth-set` responde `Logo file not found` (linha 62) e para com código de saída 1 antes de qualquer `sudo` (o `sudo` começa na linha 84). O Plymouth atual não muda.
- **Aplicar o tema** (`omarchy-theme-set`) não depende desses arquivos: não há referência a `preview.png` nem a `unlock.png` nele.
