#!/bin/sh
# Writes the parts of the WordPress config that depend on settings:
#   /etc/nginx/camp/core-redirects.conf  short admin URLs for core in a
#                                        subfolder (WP_CORE_PATH, e.g. /app)
#   /etc/nginx/camp/https.conf           whether PHP is told the request was
#                                        HTTPS (SITE_HTTPS=on|off)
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

out=/etc/nginx/camp/https.conf
case "${SITE_HTTPS:-on}" in
	on)
		{
			echo "fastcgi_param HTTPS on;"
			echo "fastcgi_param HTTP_X_FORWARDED_PROTO https;"
		} > "$out"
		;;
	off) echo "fastcgi_param HTTP_X_FORWARDED_PROTO http;" > "$out" ;;
	*) echo "camp-nginx: SITE_HTTPS must be on or off" >&2; exit 1 ;;
esac
