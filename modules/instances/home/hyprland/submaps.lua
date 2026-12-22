require("constants")
require("utils")

local RESIZE_DELTA = 50

local function escape_bind()
  hl.bind("escape", hl.dsp.submap("reset"))
end

local function resize_bind(key, x, y)
  local args = { x = x, y = y, relative = true }
  hl.bind(key, hl.dsp.window.resize(args), { repeating = true })
end

hl.define_submap(
  "group",

  function()
    hl.bind("g", hl.dsp.group.toggle())
    hl.bind("left", hl.dsp.group.prev())
    hl.bind("right", hl.dsp.group.next())
    hl.bind("l", hl.dsp.group.lock_active())
    escape_bind()
  end
)

hl.define_submap(
  "resize",

  function()
    resize_bind("left", -RESIZE_DELTA, 0)
    resize_bind("right", RESIZE_DELTA, 0)
    resize_bind("down", 0, RESIZE_DELTA)
    resize_bind("up", 0, -RESIZE_DELTA)
    escape_bind()
  end
)

hl.define_submap(
  "special",
  "reset",

  function()
    hl.bind("XF86Favorites", hl.dsp.workspace.toggle_special())
    hl.bind("k", hl.dsp.workspace.toggle_special("keepassxc"))
  end
)

hl.define_submap(
  "window",

  function()
    for _, direction in ipairs(DIRECTION_KEYS) do
      hl.bind(direction, hl.dsp.window.swap { direction = direction })
      hl.bind(first_level_key(direction), hl.dsp.window.move { into_or_create_group = direction })
      hl.bind(second_level_key(direction), hl.dsp.window.move { out_of_group = direction })
    end

    escape_bind()
  end
)

