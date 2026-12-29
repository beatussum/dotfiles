require("constants")
require("utils")

local function cmd_bind(key, cmd, subcmd, opts)
  local fullcmd = COMMANDS[cmd] .. (subcmd and " " .. subcmd or "")
  hl.bind(key, hl.dsp.exec_cmd(fullcmd), opts)
end

local function shortcut_bind(key, shortcut, opts)
  cmd_bind(key, "noctalia", "msg " .. shortcut, opts)
end

local function submap_bind(key, submap, opts)
  hl.bind(key, hl.dsp.submap(submap), opts)
end

shortcut_bind(first_level_key("a"), "panel-toggle launcher")
shortcut_bind(first_level_key("l"), "session lock")
shortcut_bind(second_level_key("l"), "panel-toggle session")
shortcut_bind(first_level_key("tab"), "window-switcher")
shortcut_bind("print", "screenshot-region")
shortcut_bind(first_level_key("c"), "panel-toggle clipboard")
shortcut_bind(first_level_key("e"), [[panel-toggle launcher ":emo "]])
cmd_bind(first_level_key("return"), "kitty")

shortcut_bind("XF86AudioPlay", "media toggle")
shortcut_bind("XF86AudioStop", "media stop")
shortcut_bind("XF86AudioPrev", "media prev")
shortcut_bind("XF86AudioNext", "media next")

shortcut_bind("XF86AudioMute", "volume-mute")
shortcut_bind("XF86AudioMicMute", "mic-mute")
shortcut_bind("XF86AudioLowerVolume", "volume-down", { repeating = true })
shortcut_bind("XF86AudioRaiseVolume", "volume-up", { repeating = true })

hl.bind(first_level_key("q"), hl.dsp.window.close())
hl.bind(first_level_key("mouse:272"), hl.dsp.window.drag(), { mouse = true })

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
submap_bind(first_level_key("p"), "special")
submap_bind(first_level_key("w"), "window")
