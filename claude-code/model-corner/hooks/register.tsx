import { atom, read, update } from 'claude-code'
import type { Register } from 'claude-code'

// Modelo atual, lido de $.session.model() e mantido em $.state.
const model = atom({ plugin: 'model-corner', key: 'model' } as const, null)

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const refresh = async () => {
      const current = await $.session.model()
      if (current !== (await read($, model))) {
        await update($, model, () => current)
      }
    }

    await refresh()
    // /model não dispara evento próprio: confere a cada 2 s e redesenha só se mudou.
    $.clock.every(2000, refresh)

    return next(e)
  })

  // Camada sob a interface do modo fullscreen: só aparece em célula vazia,
  // então nunca cobre texto. Cor "inactive" segue o tema claro/escuro.
  on('ui.render', { component: 'Underlay' }, async ($, e, next) => {
    if (e.plugin !== 'model-corner') return next(e)

    const name = await read($, model)
    if (!name) return next(e)

    const { Box, Text } = $.ui.resolve(e)

    return (
      <Box position="absolute" top={0} right={1}>
        <Text color="inactive" wrap="truncate-end">{name}</Text>
      </Box>
    )
  })
}
