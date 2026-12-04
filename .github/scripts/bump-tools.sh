#!/usr/bin/env bash
# Bumps the tool versions in php/Dockerfile (WP-CLI, Xdebug, phpredis, Imagick)
# to their latest stable releases. For WP-CLI it also writes the release's own
# published SHA-512 into WP_CLI_SHA512. Prints one "name old -> new" line per
# bump; prints nothing when everything is current.
#
# Run by .github/workflows/bump-tools.yml; works locally too:
#   .github/scripts/bump-tools.sh [path/to/Dockerfile]
set -euo pipefail

dockerfile="${1:-php/Dockerfile}"
semver='^[0-9]+\.[0-9]+\.[0-9]+$'

fetch() { curl -fsSL --retry 3 --max-time 30 "$@"; }

current() { sed -nE "s/^ARG $1=(.*)$/\1/p" "$dockerfile"; }

# Only plain x.y.z versions get in: no release candidates, and nothing that
# could smuggle text into the sed below.
check_version() {
	[[ "$2" =~ $semver ]] || { echo "bump-tools: unexpected $1 version '$2'" >&2; exit 1; }
}

set_arg() { sed -i.bak -E "s/^ARG $1=.*/ARG $1=$2/" "$dockerfile" && rm -f "$dockerfile.bak"; }

# PECL extensions: stable.txt is the newest stable release (latest.txt can be
# a beta or release candidate).
bump_pecl() {
	local arg="$1" package="$2" old new
	old="$(current "$arg")"
	new="$(fetch "https://pecl.php.net/rest/r/$package/stable.txt" | tr -d '[:space:]')"
	check_version "$package" "$new"
	if [ "$new" != "$old" ]; then
		set_arg "$arg" "$new"
		echo "$package $old -> $new"
	fi
}

bump_wp_cli() {
	local old new sha auth=()
	old="$(current WP_CLI_VERSION)"
	[ -n "${GITHUB_TOKEN:-}" ] && auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
	# GitHub's "latest release" excludes drafts and pre-releases.
	new="$(fetch ${auth[@]+"${auth[@]}"} https://api.github.com/repos/wp-cli/wp-cli/releases/latest \
		| sed -nE 's/^ *"tag_name": *"v?([^"]*)".*/\1/p' | head -n 1)"
	check_version wp-cli "$new"
	[ "$new" = "$old" ] && return 0
	sha="$(fetch "https://github.com/wp-cli/wp-cli/releases/download/v$new/wp-cli-$new.phar.sha512" \
		| awk '{print $1}')"
	[[ "$sha" =~ ^[0-9a-f]{128}$ ]] || { echo "bump-tools: no valid SHA-512 for wp-cli $new" >&2; exit 1; }
	set_arg WP_CLI_VERSION "$new"
	set_arg WP_CLI_SHA512 "$sha"
	echo "wp-cli $old -> $new"
}

bump_wp_cli
bump_pecl XDEBUG_VERSION xdebug
bump_pecl PHPREDIS_VERSION redis
bump_pecl IMAGICK_VERSION imagick
