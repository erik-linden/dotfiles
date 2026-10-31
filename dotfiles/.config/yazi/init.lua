-- yazi's Lua setup, run at startup.

-- Git status signs in the file list (the git plugin, see yazi.toml). Without
-- the plugin installed, yazi still starts, just without the signs.
pcall(function()
    require("git"):setup({ order = 1500 })
end)
