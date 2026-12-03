local wezterm = require 'wezterm'
local config = {}

-- [[ Your Original Config (All Good!) ]]
config.color_scheme = 'catppuccin-mocha'
config.hide_tab_bar_if_only_one_tab = true
config.initial_cols = 120
config.initial_rows = 24

-- IosevkaTerm Nerd Font, Mono variant: icons are forced to one cell so prompt glyphs never misalign.
config.font = wezterm.font("IosevkaTerm Nerd Font Mono", {weight="Regular", stretch="Normal", style="Normal"})

-- [[ Translucent + blurred background (matches the Ghostty config) ]]
config.window_background_opacity = 0.75

local is_windows = wezterm.target_triple:find('windows') ~= nil
if is_windows then
  -- Acrylic = frosted-glass blur behind the window (Windows 11)
  config.win32_system_backdrop = 'Acrylic'

  -- PowerShell 7 by default (MSYS2 zsh is far too slow when every process spawn is AV-scanned).
  config.default_prog = { 'pwsh.exe', '-NoLogo' }
  config.launch_menu = {
    { label = 'PowerShell 7', args = { 'pwsh.exe', '-NoLogo' } },
    { label = 'Ubuntu (WSL)', args = { 'wsl.exe', '-d', 'Ubuntu', '--cd', '~' } },
    {
      -- zsh from MSYS2 as a login shell, Windows PATH inherited so native tools work.
      label = 'zsh (MSYS2)',
      args = { 'C:/msys64/usr/bin/zsh.exe', '-l' },
      set_environment_variables = {
        MSYSTEM = 'UCRT64',
        CHERE_INVOKING = '1',
        MSYS2_PATH_TYPE = 'inherit',
        MSYS = 'winsymlinks:nativestrict',
      },
    },
    { label = 'Windows PowerShell 5.1', args = { 'powershell.exe', '-NoLogo' } },
  }
end

-- [[ 1. New Quality-of-Life Additions ]]
config.window_padding = {
  left = 10,
  right = 10,
  top = 10,
  bottom = 5,
}
config.default_cwd = "CurrentPane"

-- [[ 2. Leader Key Setup (like Tmux/Vim) ]]
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

-- [[ 3. Main Keybindings ]]
config.keys = {
  -- Pane Navigation (Alt + h,j,k,l)
  { key = 'h', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Right' },

  -- Pane Splitting (Leader + -)
  {
    key = '-',
    mods = 'LEADER',
    action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
  },

  -- Tab Management (Leader + c, n, p, w)
  {
    key = 'c',
    mods = 'LEADER',
    action = wezterm.action.SpawnTab 'CurrentPaneDomain',
  },
  { key = 'n', mods = 'LEADER', action = wezterm.action.ActivateTabRelative(1) },
  { key = 'p', mods = 'LEADER', action = wezterm.action.ActivateTabRelative(-1) },
  {
    key = 'w',
    mods = 'LEADER',
    action = wezterm.action.CloseCurrentPane { confirm = true },
  },
}

return config
