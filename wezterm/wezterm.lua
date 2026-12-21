local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.font = wezterm.font("monospace")
config.font_size = 14.0
config.window_padding = { left = 6, right = 6, top = 6, bottom = 6 }
config.scrollback_lines = 10000
config.default_cursor_style = "SteadyBlock"

-- Тема, перенесённая из foot/tmux
config.colors = {
  foreground = "#ffffff",
  background = "#242424",

  tab_bar = {
    background = "#303030",
    active_tab = { bg_color = "#0087af", fg_color = "#ffffff", intensity = "Bold" },
    inactive_tab = { bg_color = "#303030", fg_color = "#bcbcbc" },
    inactive_tab_hover = { bg_color = "#3a3a3a", fg_color = "#bcbcbc" },
    new_tab = { bg_color = "#303030", fg_color = "#bcbcbc" },
    new_tab_hover = { bg_color = "#3a3a3a", fg_color = "#ffffff" },
  },
}

return config
