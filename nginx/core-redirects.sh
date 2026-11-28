#!/bin/sh
# Writes the short-admin-URL redirects for WordPress core in a subfolder
# (WP_CORE_PATH, e.g. /app or /wp). Core at the web root needs none.
set -eu

mkdir -p /etc/nginx/camp
out=/etc/nginx/camp/core-redirects.conf
core="${WP_CORE_PATH:-}"
core="${core%/}"

case "$core" in
	"") : > "$out" ;;
	/*[!A-Za-z0-9/_-]* | *..*) echo "camp-nginx: WP_CORE_PATH must be a plain path like /app" >&2; exit 1 ;;
	/*)
		{
			echo "rewrite ^/wp-admin/?\$ $core/wp-admin/ redirect;"
			echo "rewrite ^/wp-login\\.php\$ $core/wp-login.php redirect;"
		} > "$out"
		;;
	*) echo "camp-nginx: WP_CORE_PATH must start with / (e.g. /app), or be empty" >&2; exit 1 ;;
esac
