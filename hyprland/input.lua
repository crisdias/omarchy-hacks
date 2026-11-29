-- Trechos para ~/.config/hypr/input.lua.

-- Quatro dedos para cima abrem a visão de janelas (ver ../window-overview); para baixo, fecham.
local overview_path = os.getenv("HOME") .. "/.local/share/helpdesk-window-overview/shell.qml"
hl.gesture({ fingers = 4, direction = "up", action = function()
  hl.exec_cmd("quickshell -n -p " .. overview_path)
end })
hl.gesture({ fingers = 4, direction = "down", action = function()
  hl.exec_cmd("quickshell kill -p " .. overview_path)
end })

-- Três dedos para baixo escondem as janelas; para cima, restauram (ver ../show-desktop).
hl.gesture({ fingers = 3, direction = "down", action = function() hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/show-desktop hide") end })
hl.gesture({ fingers = 3, direction = "up", action = function() hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/show-desktop restore") end })

-- Layout ABNT2 com AltGr + - = — e AltGr + . = … (ver ../xkb-brcris).
hl.config({
  input = {
    kb_layout = "brcris",
  },
})
