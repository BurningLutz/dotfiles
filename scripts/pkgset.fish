set BASE (dirname (status filename))
set -x PKGSETS_STATE_PATH ~/.local/state/dotfiles/pkgsets
set -x PKGSETS_PATH       $BASE/../nix/pkgsets


function available_pkgsets
  for dir in $PKGSETS_PATH/*/
    basename -- $dir
  end
end


function include -a pkgset
  argparse --name="pkgset include" "all" -- $argv
  or exit 2

  # --all is used.
  if set -q _flag_all
    set -l pkgsets (available_pkgsets)
    write_pkgsets pkgsets

    return
  # no pkgset is provided.
  else if test -z "$pkgset"
    echo No package set provided.
    exit 3
  else
    set pkgset (basename $pkgset)

    # pkgset not available.
    if ! contains -- $pkgset (available_pkgsets)
      echo Package set "$pkgset" is not available.
      exit 4
    end

    read_pkgsets pkgsets

    if ! contains $pkgset $pkgsets
      # sort pkgsets first.
      set pkgsets (string collect -- $pkgsets $pkgset | sort)
      write_pkgsets pkgsets
    end
  end
end


function exclude -a pkgset
  argparse --name="pkgset exclude" "all" -- $argv
  or exit 2

  # --all is used.
  if set -q _flag_all
    rm -f $PKGSETS_STATE_PATH

    return
  # no pkgset is provided.
  else if test -z "$pkgset"
    echo No package set provided.
    exit 3
  else
    set pkgset (basename $pkgset)

    read_pkgsets pkgsets

    if set ix (contains -i $pkgset $pkgsets)
      set -e pkgsets[$ix]
    else
      echo Package set "$pkgset" is not included.
      exit 5
    end

    # no pkgsets left, remove the file.
    if test (count $pkgsets) -eq 0
      rm -f $PKGSETS_STATE_PATH
    else
      write_pkgsets pkgsets
    end
  end
end


function read_pkgsets -S -a var
  if test -e $PKGSETS_STATE_PATH
    set $var (cat $PKGSETS_STATE_PATH)
  end
end


function write_pkgsets -S -a var
  mkdir -p (dirname $PKGSETS_STATE_PATH)
  string collect -- $$var > $PKGSETS_STATE_PATH
end


function list
  set -l available (available_pkgsets)
  # test if file exists and is not empty.
  if test -e $PKGSETS_STATE_PATH; and test -s $PKGSETS_STATE_PATH
    read_pkgsets pkgsets

    echo -e "\e[0;32mIncluded package sets are:\e[0m"
    for pkgset in $pkgsets
      if contains -- $pkgset $available
        echo $pkgset
      else
        echo $pkgset '(missing)'
      end
    end
  else
    echo -e "\e[0;31mNo package set included.\e[0m"
  end

  # list available package sets.
  echo -e "\e[0;32mAvailable package sets are:\e[0m"
  for pkgset in $available
    echo $pkgset
  end
end
