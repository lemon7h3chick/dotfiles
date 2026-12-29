function removeapp --description "Remove an AppImage added with addapp"
    if test (count $argv) -ne 1
        echo "Usage: removeapp name. Installed:"
        for a in ~/Applications/*.AppImage
            echo "  "(basename $a .AppImage)
        end
        return 1
    end

    set -l id $argv[1]
    if not test -f ~/Applications/$id.AppImage
        echo "No app named $id"
        return 1
    end

    set -l files
    for f in ~/Applications/$id.AppImage ~/.local/share/applications/$id.desktop ~/.local/share/icons/$id.{png,svg}
        test -e $f; and set -a files $f
    end

    printf '%s\n' $files
    read -l -P "Permanently delete these? [y/N] " ok
    test "$ok" = y; or return 0
    rm $files
    qs kill
    qs -d
end
