function diff_items --description 'List entries in DIR1 that do not exist in DIR2 (names only, default depth 1)'
    argparse --name diff_items h/help 'd/depth=!_validate_int --min 1' -- $argv
    or return 2

    if set -q _flag_help
        echo 'Usage: diff_items [-d|--depth N] DIR1 DIR2'
        echo 'List entries of DIR1 (relative paths, up to depth N; default 1) missing from DIR2.'
        echo 'Only names/paths are compared, never file contents. Directories end with /.'
        echo 'Exit status: 0 if nothing is missing, 1 if something is, 2 on usage error.'
        return 0
    end

    if test (count $argv) -ne 2
        echo 'diff_items: expected exactly two directories (see --help)' >&2
        return 2
    end

    set -l depth 1
    set -q _flag_depth; and set depth $_flag_depth

    set -l dir1 $argv[1]
    set -l dir2 $argv[2]
    for d in $dir1 $dir2
        if not test -d "$d"
            echo "diff_items: not a directory: $d" >&2
            return 2
        end
    end

    # Collect DIR1 entries as paths relative to DIR1 (NUL-safe for odd names).
    pushd $dir1; or return 2
    set -l items (command find . -mindepth 1 -maxdepth $depth -print0 | string split0 | string replace -r -- '^\./' '' | path sort)
    popd

    set -l missing 0
    for item in $items
        # When a parent directory is already missing from DIR2, it was reported once; skip its children.
        set -l parent (path dirname -- $item)
        if test "$parent" != .; and not test -e "$dir2/$parent"
            continue
        end

        if not test -e "$dir2/$item"; and not test -L "$dir2/$item"
            set missing 1
            if test -d "$dir1/$item"; and not test -L "$dir1/$item"
                echo "$item/"
            else
                echo $item
            end
        end
    end

    test $missing -eq 0
end
