# nginx for local WordPress sites: ghcr.io/builtnorth/camp-nginx.
#
# The official nginx image from Docker Hub with a WordPress config. Two settings
# (environment variables on the web service) fit it to a site's layout:
#
#   WEBROOT        the folder nginx serves       default /var/www/html/public
#   WP_CORE_PATH   WordPress core's URL path      default /app
#                  (/wp for Bedrock, empty for core at the web root)
#   SITE_HTTPS     tell PHP the request was HTTPS default on
#                  (off for plain http://localhost, without OrbStack)
#
# PHP-FPM is expected at php:9000, as in camp's compose.yaml.
FROM nginx:stable

ENV WEBROOT=/var/www/html/public \
	WP_CORE_PATH=/app \
	SITE_HTTPS=on

# The official image fills in templates/*.template at start-up and runs the
# scripts in /docker-entrypoint.d/ before nginx starts.
COPY default.conf.template /etc/nginx/templates/default.conf.template
COPY --chmod=0755 core-redirects.sh /docker-entrypoint.d/40-camp-core-redirects.sh

LABEL org.opencontainers.image.source="https://github.com/builtnorth/camp"
LABEL org.opencontainers.image.description="nginx for local WordPress sites, with a configurable web root and core path"
LABEL org.opencontainers.image.licenses="GPL-3.0-or-later"
