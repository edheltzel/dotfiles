local config_dir = debug.getinfo(1, "S").source:gsub("^@", ""):match("(.*/)") or "./"
package.path = config_dir .. "lua/?.lua;" .. package.path

require("workflow")
require("keymaps.config")
require("keymaps.popups")
