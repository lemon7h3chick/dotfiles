function addapp --description "Add an AppImage to the launcher"
    if not test -f "$argv[1]"
        echo "Usage: addapp file.AppImage [Name]"
        return 1
    end

    set -l src (realpath $argv[1])
    set -l name (string replace -ri '\.appimage$' '' (basename $src))
    set -q argv[2]; and set name $argv[2]
    set -l id (string lower $name | string replace -ra '[^a-z0-9]+' '-' | string trim -c '-')
    set -l dest ~/Applications/$id.AppImage

    mkdir -p ~/Applications ~/.local/share/applications ~/.local/share/icons ~/.cache
    if test "$src" != "$dest"
        mv -i $src $dest; or return 1
    end
    chmod +x $dest

    # Get the logo
    set -l icon application-x-executable
    set -l tmp (mktemp -d -p ~/.cache)
    pushd $tmp
    $dest --appimage-extract >/dev/null
    if test -e squashfs-root/.DirIcon
        set -l ext png
        head -c 1000 squashfs-root/.DirIcon | grep -qa '<svg'; and set ext svg
        cp -L squashfs-root/.DirIcon ~/.local/share/icons/$id.$ext
        and set icon ~/.local/share/icons/$id.$ext
    end
    popd
    rm -rf $tmp

    printf '%s\n' "[Desktop Entry]" "Type=Application" "Name=$name" \
        "Exec=$dest" "Icon=$icon" "Terminal=false" >~/.local/share/applications/$id.desktop

    qs kill
    qs -d
    echo "Added $name"
end
