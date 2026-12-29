require("constants")

hl.on("hyprland.start", function() hl.exec_cmd(COMMANDS["noctalia"]) end)

hl.on(
  "hyprland.start",

  function()
    hl.exec_cmd(COMMANDS["noctalia"] .. " msg greeter-sync")
  end
)
