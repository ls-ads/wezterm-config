local wezterm = require 'wezterm'
local config = {}

-- Center the window on the active monitor at startup
wezterm.on('gui-startup', function(cmd)
  local _, _, window = wezterm.mux.spawn_window(cmd or {})
  local gui_win = window:gui_window()
  if gui_win then
    local screen = wezterm.gui.screens().active
    local dims = gui_win:get_dimensions()
    local x = screen.x + math.floor((screen.width - dims.pixel_width) / 2)
    local y = screen.y + math.floor((screen.height - dims.pixel_height) / 2)
    gui_win:set_position(x, y)
  end
end)

-- [[ Theme: Catppuccin Mocha + Borderless Frosted Glass UI ]]
config.color_scheme = 'catppuccin-mocha'
config.initial_cols = 120
config.initial_rows = 24

-- Iosevka Nerd Font, Mono variant: icons are forced to one cell so prompt glyphs never misalign.
config.font = wezterm.font('Iosevka Nerd Font Mono', { weight = 'Regular', stretch = 'Normal', style = 'Normal' })

-- Borderless window: strips native titlebar & thick frame while keeping invisible edge resize handles.
-- Tip: hold Ctrl+Shift and left-drag anywhere to move the window (or use Win+Arrows to snap).
config.window_decorations = 'RESIZE'

-- Clean Catppuccin Mocha frosted glass translucency (no heavy per-cell alpha or gradient shader passes)
config.window_background_opacity = 0.72

-- Subtle depth for inactive WezTerm panes
config.inactive_pane_hsb = {
  saturation = 0.85,
  brightness = 0.78,
}

-- Minimal glass-friendly tab bar (hidden when only 1 tab; bottom-aligned so it never fights tmux's top bar)
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.colors = {
  tab_bar = {
    background = 'rgba(17, 17, 27, 0.0)',
    active_tab = {
      bg_color = '#b4befe',
      fg_color = '#11111b',
      intensity = 'Bold',
    },
    inactive_tab = {
      bg_color = '#313244',
      fg_color = '#a6adc8',
    },
    inactive_tab_hover = {
      bg_color = '#45475a',
      fg_color = '#cdd6f4',
    },
    new_tab = {
      bg_color = 'rgba(49, 50, 68, 0.5)',
      fg_color = '#b4befe',
    },
    new_tab_hover = {
      bg_color = '#45475a',
      fg_color = '#cdd6f4',
    },
  },
}

-- Airy padding around the borderless glass edges
config.window_padding = {
  left = 14,
  right = 14,
  top = 12,
  bottom = 10,
}

local is_windows = wezterm.target_triple:find('windows') ~= nil
local is_macos = wezterm.target_triple:find('darwin') ~= nil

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
elseif is_macos then
  config.macos_window_background_blur = 30
end

-- [[ Leader Key Setup (like Tmux/Vim) ]]
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

-- [[ Main Keybindings ]]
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
