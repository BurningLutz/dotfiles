status is-interactive; or return

complete -c pkgset -f

complete -c pkgset -n 'test (count (commandline -opc)) -eq 1' -l help -d 'Show usage'
complete -c pkgset -n 'test (count (commandline -opc)) -eq 1' -a list -d 'Show selected and available sets'
complete -c pkgset -n 'test (count (commandline -opc)) -eq 1' -a include -d 'Select package sets'
complete -c pkgset -n 'test (count (commandline -opc)) -eq 1' -a exclude -d 'Deselect package sets'

set -l takes_set 'test (count (commandline -opc)) -eq 2; and __fish_seen_subcommand_from include exclude'
complete -c pkgset -n "$takes_set" -l all -d 'Apply to all sets'
complete -c pkgset -n "$takes_set" -a '(path basename ./nix/pkgsets/*/)'
