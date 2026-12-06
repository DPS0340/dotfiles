-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices
config.color_scheme = "Catppuccin Mocha"
config.font = wezterm.font "JetBrainsMono Nerd Font"
config.font_size = 14

config.audible_bell = "Disabled"

-- Kime's Wayland frontend fails on this KDE setup; use its XIM backend.
if wezterm.target_triple:find("linux") and os.getenv("XMODIFIERS") == "@im=kime" then
  config.enable_wayland = false
  config.use_ime = true
  config.xim_im_name = "kime"
end

-- config.front_end = "WebGpu"

-- Ctrl+Shift+C copies WezTerm's own selection. With none, WezTerm's default
-- would put an empty string on the clipboard, wiping what tmux just copied:
-- in tmux, whose mouse selection WezTerm never sees, it sends tmux the copy
-- key instead (user-keys[0] in ~/.tmux.conf); elsewhere it does nothing.
local tmux_copy_key = '\x1b[5;30199~'
local copy = wezterm.action_callback(function(window, pane)
  if window:get_selection_text_for_pane(pane) ~= '' then
    window:perform_action(wezterm.action.CopyTo 'Clipboard', pane)
  elseif (pane:get_foreground_process_name() or ''):match('/tmux$') then
    window:perform_action(wezterm.action.SendString(tmux_copy_key), pane)
  end
end)
config.keys = {
  { key = 'c', mods = 'SHIFT|CTRL', action = copy },
  { key = 'C', mods = 'SHIFT|CTRL', action = copy },
  { key = 'C', mods = 'CTRL', action = copy },
}

return config
