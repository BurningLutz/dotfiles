# build means to produce all files needed by `home-manager switch`
source pkgset.fish

mkdir -p ~/.config/nix
mkdir -p ~/.config/home-manager
cp ../nix/nix.conf ~/.config/nix/
cp ../nix/home.nix ~/.config/home-manager/

set -x DOTFILES_ROOT (realpath ..)
nix eval --raw -f ../nix/gencons.nix > ~/.config/home-manager/cons.nix
