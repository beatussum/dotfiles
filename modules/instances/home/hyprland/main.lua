require("constants")

hl.config {
  general = {
    gaps_in = 2,
    gaps_out = 10,
    allow_tearing = true,
  },

  decoration = {
    rounding = 5,
    active_opacity = .9,
    inactive_opacity = .6,
    dim_inactive = true,
    dim_strength = .2,

    blur = {
      brightness = 1.5,
      special = true,
    },
  },

  input = {
    focus_on_close = 1,

    touchpad = {
      natural_scroll = true,
      disable_while_typing = false,
      scroll_factor = .4,
      tap_to_click = false,
      drag_lock = 1,
    },
  },

  group = {
    insert_after_current = false,

    groupbar = {
      font_size = 14,
      height = 24,
      scrolling = false,
      middle_click_close = false,
      blur = true,
    },
  },

  misc = {
    disable_hyprland_logo = true,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = true,
    session_lock_xray = true,
    session_lock_blur = true,
    initial_workspace_tracking = 2,
    middle_click_paste = false,
    render_unfocused_fps = 30,
  },

  binds = {
    workspace_center_on = 0,
    movefocus_cycles_groupfirst = true,
  },

  opengl = {
    nvidia_anti_flicker = false,
  },

  render = {
    new_render_scheduling = true,
  },

  cursor = {
    inactive_timeout = 5,
  },

  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
}

hl.gesture {
  fingers = 3,
  direction = "horizontal",
  action = "workspace",
}

hl.on(
  "hyprland.start",

  function()
    hl.dsp.exec_cmd(COMMANDS["caelestia"])
  end
)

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
