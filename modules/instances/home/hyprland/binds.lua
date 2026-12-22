require("constants")
require("utils")

local function shortcut_bind(key, shortcut, opts)
  hl.bind(
    key,
    hl.dsp.global("caelestia:" .. shortcut),
    opts
  )
end

local function cmd_bind(key, cmd, subcmd, opts)
  local fullcmd = COMMANDS[cmd] .. (subcmd and " " .. subcmd or "")
  hl.bind(key, hl.dsp.exec_cmd(fullcmd), opts)
end

local function caelestia_cli_bind(key, subcmd, opts)
  cmd_bind(key, "caelestia-cli", subcmd, opts)
end

local function wpctl_bind(key, subcmd, opts)
  cmd_bind(key, "wpctl", subcmd, opts)
end

local function submap_bind(key, submap, opts)
  hl.bind(key, hl.dsp.submap(submap), opts)
end

shortcut_bind(first_level_key("a"), "launcher")
shortcut_bind("XF86Tools", "nexus")
shortcut_bind(first_level_key("l"), "lock")
shortcut_bind(second_level_key("l"), "session")
shortcut_bind("print", "screenshot")
shortcut_bind("XF86MonBrightnessDown", "brightnessDown", { repeating = true })
shortcut_bind("XF86MonBrightnessUp", "brightnessUp", { repeating = true })
caelestia_cli_bind(first_level_key("c"), "clipboard")
caelestia_cli_bind(first_level_key("e"), "emoji -p")
cmd_bind(first_level_key("return"), "kitty")
wpctl_bind("XF86AudioMute", "set-mute @DEFAULT_AUDIO_SINK@ toggle")
wpctl_bind("XF86AudioMicMute", "set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
wpctl_bind("XF86AudioLowerVolume", "set-volume @DEFAULT_AUDIO_SINK@ 5%-", { repeating = true })
wpctl_bind("XF86AudioRaiseVolume", "set-volume @DEFAULT_AUDIO_SINK@ 5%+", { repeating = true })

hl.bind(first_level_key("q"), hl.dsp.window.close())

hl.bind(
  first_level_key("mouse:272"),
  hl.dsp.window.drag(),

  {
    drag = true,
    mouse = true
  }
)

hl.bind(first_level_key("s"), hl.dsp.workspace.toggle_special())
hl.bind(second_level_key("s"), hl.dsp.window.move { workspace = "special" })

for i, key in ipairs(WORKSPACE_KEYS) do
  hl.bind(first_level_key(key), hl.dsp.focus { workspace = i })
  hl.bind(second_level_key(key), hl.dsp.window.move { workspace = i })
end

for _, direction in ipairs(DIRECTION_KEYS) do
  hl.bind(first_level_key(direction), hl.dsp.focus { direction = direction })
end

submap_bind(first_level_key("g"), "group")
submap_bind(first_level_key("r"), "resize")
submap_bind("XF86Favorites", "special")
submap_bind(first_level_key("w"), "window")
