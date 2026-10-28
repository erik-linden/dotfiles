function glow --description "glow with the gruvbox-material theme"
    # (the theme is a file, and glow's config can't point to it without a full path)
    command glow --style ~/.config/glow/gruvbox-material-dark.json $argv
end
