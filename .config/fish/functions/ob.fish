function ob --description 'Run ompui inside claudebox (project + agent; internet, LAN opt-in)'
    set -l __ob_launcher /home/fipso/code/my-omp/src/sandbox.ts
    if not command -q bun
        echo 'ob: bun not on PATH' >&2
        return 127
    end
    if not test -f $__ob_launcher
        echo "ob: launcher not found: $__ob_launcher" >&2
        return 1
    end

    # Only fish can export a requested variable that wasn't exported by the
    # caller. Everything else, including mounts and env policy, lives in Bun.
    set -l __ob_args
    set -l __ob_want_env 0
    set -l __ob_verbatim 0
    for __ob_arg in $argv
        if test $__ob_verbatim -eq 1
            set -a __ob_args "$__ob_arg"
            continue
        end
        set -l __ob_spec
        if test $__ob_want_env -eq 1
            set __ob_spec "$__ob_arg"
            set __ob_want_env 0
        else
            switch $__ob_arg
                case --
                    set __ob_verbatim 1
                    set -a __ob_args --
                    continue
                case --env -e
                    set __ob_want_env 1
                    continue
                case '--env=*'
                    set __ob_spec (string sub -s 7 -- $__ob_arg)
                case '*'
                    set -a __ob_args "$__ob_arg"
                    continue
            end
        end
        if string match -qr '^[A-Za-z_][A-Za-z0-9_]*$' -- "$__ob_spec"
            if not set -q $__ob_spec
                echo "ob: --env $__ob_spec: not set in this shell, skipping" >&2
                continue
            end
            set -fx $__ob_spec $$__ob_spec
        else if not string match -qr '^[A-Za-z_][A-Za-z0-9_]*=' -- "$__ob_spec"
            echo 'ob: --env needs NAME or NAME=VALUE' >&2
            return 1
        end
        set -a __ob_args --env "$__ob_spec"
    end
    if test $__ob_want_env -eq 1
        echo 'ob: --env needs NAME or NAME=VALUE' >&2
        return 1
    end
    if isatty stdout
        printf '\e]2;ob %s\a' (basename (pwd -P))
    end
    # Do not exec: return to fish so its prompt/title is restored on exit.
    bun $__ob_launcher $__ob_args
end
