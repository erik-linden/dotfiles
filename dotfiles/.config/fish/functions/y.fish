function y --description "yazi (file manager), and cd to the directory it was in when quitting"
    set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file=$tmp
    set -l dir (cat $tmp)
    rm -f $tmp
    if test -n "$dir"; and test "$dir" != "$PWD"; and test -d "$dir"
        cd $dir
    end
end
