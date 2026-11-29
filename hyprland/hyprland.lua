-- Trechos para ~/.config/hypr/hyprland.lua (regras de janela) e looknfeel.lua.

-- TMOG (gerenciador de tarefas) e DiskTree abrem em largura total.
o.window("^com[.]tmog[.]taskmanager$", { maximize = true })
o.window("^disktree$", { maximize = true })

-- looknfeel.lua: cantos levemente arredondados nas janelas.
hl.config({ decoration = { rounding = 6 } })
