# PHP-FPM for local WordPress sites: ghcr.io/builtnorth/camp-php:<PHP version>.
#
# Built on the official PHP image from Docker Hub. GitHub Actions builds one
# image per PHP version (PHP_VERSION) and rebuilds weekly, so security fixes in
# the official base images get in.
ARG PHP_VERSION=8.4

FROM composer:2 AS composer

FROM php:${PHP_VERSION}-fpm

ARG PHP_VERSION
# Tool versions, bumped by hand. A new WP-CLI version needs its release's .sha512
# in WP_CLI_SHA512 too (the build fails until it matches).
ARG WP_CLI_VERSION=2.12.0
ARG WP_CLI_SHA512=be928f6b8ca1e8dfb9d2f4b75a13aa4aee0896f8a9a0a1c45cd5d2c98605e6172e6d014dda2e27f88c98befc16c040cbb2bd1bfa121510ea5cdf5f6a30fe8832
ARG XDEBUG_VERSION=3.5.3
# Xdebug 3.5 needs PHP 8.0+; 3.1 is the last release for PHP 7.4.
ARG XDEBUG_VERSION_PHP74=3.1.6
ARG PHPREDIS_VERSION=6.3.0
ARG IMAGICK_VERSION=3.8.1

# Extensions WordPress and our plugins use: database, images (WebP, plus AVIF
# on PHP 8.1+), intl, zip, exif, opcache, bcmath, Redis. Xdebug is installed but
# off until XDEBUG_MODE turns it on.
RUN set -eux; \
	case "$PHP_VERSION" in \
		7.4|8.0) avif=""; avif_dev="" ;; \
		*) avif="--with-avif"; avif_dev="libavif-dev" ;; \
	esac; \
	case "$PHP_VERSION" in \
		7.4) xdebug="$XDEBUG_VERSION_PHP74" ;; \
		*) xdebug="$XDEBUG_VERSION" ;; \
	esac; \
	# PHP 8.5 has opcache built in; earlier versions install it as an extension.
	case "$PHP_VERSION" in \
		7.4|8.0|8.1|8.2|8.3|8.4) opcache="opcache" ;; \
		*) opcache="" ;; \
	esac; \
	# PHP 7.4 and 8.0 images are on Debian 11, whose support has ended: its
	# packages now come from archive.debian.org.
	if grep -q 'VERSION_CODENAME=bullseye' /etc/os-release; then \
		echo 'deb http://archive.debian.org/debian bullseye main' > /etc/apt/sources.list; \
		echo 'deb http://archive.debian.org/debian-security bullseye-security main' >> /etc/apt/sources.list; \
		rm -f /etc/apt/sources.list.d/*; \
	fi; \
	apt-get update; \
	apt-get install -y --no-install-recommends \
		$avif_dev libwebp-dev libjpeg62-turbo-dev libpng-dev libfreetype-dev \
		libicu-dev libzip-dev libmagickwand-dev \
		mariadb-client msmtp-mta git unzip less; \
	docker-php-ext-configure gd $avif --with-webp --with-jpeg --with-freetype; \
	docker-php-ext-install -j"$(nproc)" mysqli pdo_mysql gd intl zip exif $opcache bcmath; \
	pecl install "redis-${PHPREDIS_VERSION}" "imagick-${IMAGICK_VERSION}" "xdebug-${xdebug}"; \
	docker-php-ext-enable redis imagick xdebug; \
	rm -rf /var/lib/apt/lists/* /tmp/pear

# WP-CLI, verified against its published SHA-512.
RUN set -eux; \
	curl -fsSL -o /usr/local/bin/wp "https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar"; \
	echo "${WP_CLI_SHA512}  /usr/local/bin/wp" | sha512sum -c -; \
	chmod +x /usr/local/bin/wp

COPY --from=composer /usr/bin/composer /usr/local/bin/composer

COPY php.ini /usr/local/etc/php/conf.d/zz-site.ini
COPY xdebug.ini /usr/local/etc/php/conf.d/zz-xdebug.ini
COPY msmtprc /etc/msmtprc
# The MariaDB client (WP-CLI's db commands) checks the database server's
# certificate; the wrapper skips that check so MySQL works too (see the script).
COPY mysql-client-wrapper.sh /usr/local/bin/mysql-client-wrapper

RUN set -eux; \
	chmod 0644 /etc/msmtprc; \
	chmod 0755 /usr/local/bin/mysql-client-wrapper; \
	for name in mariadb mariadb-dump mariadb-check mysql mysqldump mysqlcheck; do \
		ln -s mysql-client-wrapper "/usr/local/bin/$name"; \
	done

# WP-CLI and Composer run as www-data and need somewhere to cache.
ENV HOME=/tmp COMPOSER_HOME=/tmp/composer

# Marks a camp dev container, so local-only code can check getenv('CAMP')
# (as code once checked Lando's LANDO). Never set on a real server.
ENV CAMP=1

WORKDIR /var/www/html

LABEL org.opencontainers.image.source="https://github.com/builtnorth/camp"
LABEL org.opencontainers.image.description="PHP-FPM for local WordPress sites: WP-CLI, Composer, Redis, Imagick, Xdebug (off), mail to Mailpit"
LABEL org.opencontainers.image.licenses="GPL-3.0-or-later"
