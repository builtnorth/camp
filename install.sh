#!/bin/sh
#
# Installs the camp command:
#
#   curl -fsSL https://raw.githubusercontent.com/builtnorth/camp/main/install.sh | sh
#
# Downloads camp to ~/.camp (or $CAMP_HOME), links ~/.local/bin/camp to it, and
# adds ~/.local/bin to your PATH in ~/.zshrc if it isn't there. Needs git; no
# admin password. Running it again updates camp.

set -eu

repo="https://github.com/builtnorth/camp.git"
camp_home="${CAMP_HOME:-$HOME/.camp}"
bin_dir="$HOME/.local/bin"

say() { printf 'camp: %s\n' "$*"; }
fail() { printf 'camp: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || fail "git is needed: run 'xcode-select --install', then this again"

if [ -d "$camp_home/.git" ]; then
	say "updating $camp_home"
	git -C "$camp_home" pull --ff-only --quiet
elif [ -e "$camp_home" ]; then
	fail "$camp_home exists but isn't a camp checkout; move it, or set CAMP_HOME"
else
	say "downloading to $camp_home"
	git clone --quiet "$repo" "$camp_home"
fi

mkdir -p "$bin_dir"
ln -sfn "$camp_home/bin/camp" "$bin_dir/camp"
say "linked $bin_dir/camp"

case ":$PATH:" in
	*":$bin_dir:"*) on_path=1 ;;
	*) on_path=0 ;;
esac
if [ "$on_path" = 0 ]; then
	rc="$HOME/.zshrc"
	line='export PATH="$HOME/.local/bin:$PATH"'
	if ! grep -qsF "$line" "$rc"; then
		printf '\n# camp\n%s\n' "$line" >> "$rc"
		say "added ~/.local/bin to PATH in $rc"
	fi
	say "open a new terminal window, then run: camp"
else
	say "done; run: camp"
fi

command -v docker >/dev/null 2>&1 || say "note: Docker isn't installed yet; install OrbStack (https://orbstack.dev)"
