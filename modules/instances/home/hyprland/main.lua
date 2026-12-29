require("constants")

hl.window_rule {
  name = "disable-transparency",
  match = { initial_class = "(librewolf|org.keepassxc.KeePassXC)" },
  opacity = "1. override 1.",
}

hl.window_rule {
  fullscreen = true,
  match = { initial_class = "org.keepassxc.KeePassXC" },
  name = "place-keepassxc",
  workspace = "special:keepassxc",
}

hl.on("hyprland.start", function() hl.exec_cmd(COMMANDS["noctalia"]) end)
