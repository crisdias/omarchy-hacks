-- Trechos para ~/.config/hypr/bindings.lua (Omarchy com config Lua do Hyprland).
-- Copie só os blocos que quiser.

-- Toque com 3 dedos no touchpad (o libinput manda clique do meio) = play/pause.
-- O filtro de dispositivo preserva o clique do meio do mouse externo.
-- Troque o nome pelo do seu touchpad (veja `hyprctl devices`).
o.bind("mouse:274", "Play/pause (touchpad 3-finger tap)", { ipc = "media.playPause" }, {
  device = { inclusive = true, list = { "znt0001:00-14e5:650e-touchpad" } },
})

-- Layout de trabalho em tiles (ver ../work-layout).
o.bind("SUPER + ALT + H", "Cris Work Layout", os.getenv("HOME") .. "/.local/bin/cris-work-layout")

-- SUPER+Z: mesmo que SUPER+ALT+F (largura total / maximizado).
o.bind("SUPER + Z", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- SUPER+.: seletor de emoji (mesmo que o SUPER+CTRL+E padrão).
o.bind("SUPER + PERIOD", "Emojis", { panel = "omarchy.emojis" })

-- SUPER+V: histórico da área de transferência (SUPER+CTRL+V continua abrindo também).
o.rebind("SUPER + V", "Clipboard manager", { panel = "omarchy.clipboard" })

-- SUPER+D: mostrar o desktop (ver ../show-desktop).
o.bind("SUPER + D", "Show desktop", os.getenv("HOME") .. "/.local/bin/show-desktop")

-- ALT+TAB estilo Windows: percorre as janelas do workspace atual por ordem de foco
-- enquanto Alt estiver pressionado. Ao soltar Alt, a próxima sequência começa
-- pela janela usada mais recentemente.
local alt_tab_windows = nil
local alt_tab_index = 1

local function alt_tab_cycle(step)
  if not alt_tab_windows then
    alt_tab_windows = {}
    local workspace = hl.get_active_workspace()
    if not workspace then return end
    for _, window in ipairs(hl.get_windows()) do
      if window.mapped and not window.hidden and window.workspace and window.workspace.id == workspace.id then
        table.insert(alt_tab_windows, { address = window.address, history = window.focus_history_id })
      end
    end
    table.sort(alt_tab_windows, function(a, b) return a.history < b.history end)
    alt_tab_index = 1
  end

  local count = #alt_tab_windows
  if count < 2 then return end
  for _ = 1, count do
    alt_tab_index = (alt_tab_index - 1 + step) % count + 1
    local window = hl.get_window('address:' .. alt_tab_windows[alt_tab_index].address)
    if window and window.mapped and not window.hidden then
      hl.dispatch(hl.dsp.focus({ window = window }))
      return
    end
  end
end

hl.on('input.keyboard.key', function(keycode, _, state)
  -- Keycodes XKB de Alt_L e Alt_R; o evento não é consumido.
  if state == 0 and (keycode == 64 or keycode == 108) then
    alt_tab_windows = nil
  end
end)

o.rebind('ALT + TAB', 'Switch recent windows', function() alt_tab_cycle(1) end)
o.rebind('ALT + SHIFT + TAB', 'Switch recent windows backwards', function() alt_tab_cycle(-1) end)
