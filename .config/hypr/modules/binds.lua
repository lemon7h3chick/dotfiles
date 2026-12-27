local apps = require("modules.programs")
local mod = "SUPER"

-- Apps
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(apps.terminal))
hl.bind(mod .. " + Space", hl.dsp.exec_cmd(apps.menu))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(apps.files))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(apps.browser))
hl.bind(mod .. " + M", hl.dsp.exec_cmd(apps.music))

-- Windows
hl.bind(mod .. " + W", hl.dsp.window.close())
hl.bind(mod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + L", hl.dsp.exit())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

for _, dir in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

for i = 1, 10 do
  local key = i % 10
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Volume and brightness keys
local function media(key, cmd)
  hl.bind(key, hl.dsp.exec_cmd(cmd), { locked = true, repeating = true })
end

media("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && qs ipc call osd volume")
media("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && qs ipc call osd volume")
media("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && qs ipc call osd volume")
media("XF86MonBrightnessUp", "brightnessctl set 5%+ && qs ipc call osd light")
media("XF86MonBrightnessDown", "brightnessctl set 5%- && qs ipc call osd light")
-- Clipboard
hl.bind(mod .. " + CTRL + V", hl.dsp.exec_cmd("qs ipc call clipboard toggle"))

-- Universal copy and paste
hl.bind(mod .. " + C", hl.dsp.send_shortcut({ mods = "CTRL", key = "Insert", window = "activewindow" }))
hl.bind(mod .. " + V", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert", window = "activewindow" }))

-- Screenshot
hl.bind("Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh"))

-- Lock
hl.bind(mod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))

-- Power Menu
hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd("qs ipc call power toggle"))

-- Wallpaper
hl.bind(mod .. " + CTRL + SPACE", hl.dsp.exec_cmd("qs ipc call wallpaper toggle"))

local function resize(x, y)
  return hl.dsp.window.resize({ x = x, y = y, relative = true })
end

-- Width: Super + minus / equal (the + key)
hl.bind("SUPER + minus", resize(-40, 0), { repeating = true })
hl.bind("SUPER + equal", resize(40, 0),  { repeating = true })

-- Height: add Shift
hl.bind("SUPER + SHIFT + minus", resize(0, -40), { repeating = true })
hl.bind("SUPER + SHIFT + equal", resize(0, 40),  { repeating = true })
