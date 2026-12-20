local hostname = io.popen("hostname"):read("*l")
local mod = "SUPER"
local terminal = "alacritty"

-- Monitors
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1,
})

-- Environment
hl.env("XCURSOR_SIZE", "24")
hl.env("HOSTNAME", hostname)
hl.env("HYPRCURSOR_SIZE", "24")

-- Autostart
hl.on("hyprland.start", function()
  hl.exec_cmd("dex -ae Hyprland")
  hl.exec_cmd("noctalia")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("udiskie")
end)

-- Configuration
hl.config({
  dwindle = {
    preserve_split = true,
  },

  general = {
    layout = "dwindle",
    gaps_in = 0,
    gaps_out = 0,
    border_size = 2,
    resize_on_border = true,

    col = {
      active_border = "rgb(4c7899)",
      inactive_border = "rgb(333333)",
    },
  },

  master = {
    new_status = "slave",
  },

  decoration = {
    rounding = 0,

    shadow = {
      enabled = false,
    },

    blur = {
      enabled = false,
    },
  },

  animations = {
    enabled = false,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
    middle_click_paste = true,
  },

  input = {
    kb_layout = "us,de",
    kb_options = "grp:caps_toggle,compose:ralt",
      follow_mouse = 1,

      touchpad = {
        natural_scroll = false,
      },
  },
})

-- Applications
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind(mod .. " + space", hl.dsp.exec_cmd("~/bin/i3-rofi"))

-- Lock screen
hl.bind(mod .. " + L", hl.dsp.exec_cmd("noctalia msg session lock"))

-- Screenshot
hl.bind(mod .. " + P", hl.dsp.exec_cmd("noctalia msg screenshot-region"))
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd("noctalia msg screenshot-window"))

hl.bind(mod .. " + H", hl.dsp.layout("preselect r"))
hl.bind(mod .. " + V", hl.dsp.layout("preselect d"))

-- Named workspaces
hl.bind("Pause", hl.dsp.focus({workspace="name:comms"}))
hl.bind("SHIFT + Pause", hl.dsp.window.move({workspace="name:comms", follow=false}))

hl.bind("Scroll_Lock", hl.dsp.focus({workspace="name:obs"}))
hl.bind("SHIFT + Scroll_Lock", hl.dsp.window.move({workspace="name:obs", follow=false}))

-- Window management
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({
  mode = "fullscreen",
  action = "toggle",
}))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.float({
  action = "toggle",
}))
hl.bind(mod .. " + SHIFT + W", hl.dsp.window.pin({
  action = "toggle",
}))

-- Directional focus and movement
for _, direction in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(mod .. " + " .. direction,
    hl.dsp.focus({ direction = direction }))

  hl.bind(mod .. " + SHIFT + " .. direction,
    hl.dsp.window.move({ direction = direction }))

  hl.bind(mod .. " + CTRL + " .. direction,
    hl.dsp.workspace.move({ monitor = direction }))
end

-- Alternative window movement
for key, direction in pairs({
  j = "left",
  k = "down",
  l = "up",
  semicolon = "right",
}) do
  hl.bind(mod .. " + SHIFT + " .. key,
    hl.dsp.window.move({ direction = direction }))
end

-- Workspaces
for i = 1, 10 do
  local key = tostring(i % 10)

  hl.bind(mod .. " + " .. key,
    hl.dsp.focus({ workspace = i }))

  hl.bind(mod .. " + SHIFT + " .. key,
    hl.dsp.window.move({
      workspace = i,
      follow = false,
    }))
end

-- Scratchpad
hl.bind(mod .. " + SHIFT + BackSpace",
  hl.dsp.window.move({
    workspace = "special:scratchpad",
    follow = false,
  }))

hl.bind(mod .. " + backslash",
  hl.dsp.workspace.toggle_special("scratchpad"))

-- Mouse interaction
hl.bind(mod .. " + mouse:272",
  hl.dsp.window.drag(), { mouse = true })

hl.bind(mod .. " + mouse:273",
  hl.dsp.window.resize(), { mouse = true })

-- Resize mode
hl.bind(mod .. " + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
  for key, size in pairs({
    left  = { x = -10, y = 0 },
    right = { x = 10, y = 0 },
    up    = { x = 0, y = -10 },
    down  = { x = 0, y = 10 },
  }) do
    hl.bind(key, hl.dsp.window.resize({
      x = size.x,
      y = size.y,
      relative = true,
    }), { repeating = true })
  end

  hl.bind("Return", hl.dsp.submap("reset"))
  hl.bind("Escape", hl.dsp.submap("reset"))
  hl.bind(mod .. " + R", hl.dsp.submap("reset"))
end)

-- Session management
hl.bind(mod .. " + SHIFT + C",
  hl.dsp.exec_cmd("hyprctl reload"))

hl.bind(mod .. " + SHIFT + E",
  hl.dsp.exec_cmd("noctalia msg panel-toggle session"))

-- Multimedia keys
local multimedia = {
  XF86AudioRaiseVolume = "noctalia msg volume-up 5",
  XF86AudioLowerVolume = "noctalia msg volume-down 5",
  XF86MonBrightnessUp = "noctalia msg brightness-up",
  XF86MonBrightnessDown = "noctalia msg brightness-down",
}

for key, command in pairs(multimedia) do
  hl.bind(key, hl.dsp.exec_cmd(command), {
    locked = true,
    repeating = true,
  })
end

hl.bind("XF86AudioMute",
  hl.dsp.exec_cmd("noctalia msg volume-mute"),
  { locked = true })

hl.bind("XF86AudioMicMute",
  hl.dsp.exec_cmd("noctalia msg mic-mute"),
  { locked = true })

-- Window assignments
hl.window_rule({
  name = "monitoring-dashboard",
  match = {
    class = "[Cc]hromium",
    title = "Knut-Gaming - Dashboards",
  },
  workspace = "name:mon silent",
})

-- Load system specific configuration
local file = io.open(os.getenv("HOME") .. "/.config/hypr/hosts/" .. hostname .. ".lua", "r")
if file then
  file:close()
  require("hosts/" .. hostname)
end
