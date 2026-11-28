-- AUTOSTART

hl.on('hyprland.start', function()
  hl.exec_cmd('hyprsunset -t 3000')
  hl.exec_cmd('awww-daemon & ~/.config/scripts/wall.sh')
  hl.exec_cmd('waybar')
  hl.exec_cmd('swaync')
  hl.exec_cmd('ghostty', { workspace = '1 silent' })
  hl.exec_cmd('brave')
  hl.dispatch(hl.dsp.focus({ workspace = 3 }))
end)
