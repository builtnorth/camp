#!/bin/sh
# Installed as mariadb, mariadb-dump, mariadb-check and their mysql* names in /usr/local/bin,
# ahead of the real clients on PATH.
#
# MySQL's TLS certificate is self-signed, and the MariaDB client checks it by
# default. WP-CLI calls the client with --no-defaults, so an option file can't
# turn the check off; this adds the flag to every call instead. Local only:
# the database is on the Compose network and never published.
set -eu

case "$(basename "$0")" in
	mysql | mariadb) real=/usr/bin/mariadb ;;
	mysqldump | mariadb-dump) real=/usr/bin/mariadb-dump ;;
	mysqlcheck | mariadb-check) real=/usr/bin/mariadb-check ;;
	*) echo "mysql-client-wrapper: unknown name $(basename "$0")" >&2; exit 1 ;;
esac

# Option-file flags have to come first, so the extra flag goes after one.
case "${1:-}" in
	--no-defaults | --print-defaults | --defaults-file=* | --defaults-extra-file=* | --defaults-group-suffix=*)
		first="$1"
		shift
		exec "$real" "$first" --disable-ssl-verify-server-cert "$@"
		;;
esac
exec "$real" --disable-ssl-verify-server-cert "$@"
