<?php
/**
 * WordPress settings for a plain WordPress site made by `camp new`.
 *
 * Every value comes from .env (next to this file, outside the web root), so
 * nothing secret is in here and the file can be committed. Core is in public/.
 */

/**
 * Reads .env: KEY=value lines, optional quotes, ${OTHER} references.
 */
( static function () {
	$file = __DIR__ . '/.env';
	if ( ! is_readable( $file ) ) {
		return;
	}
	foreach ( file( $file, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES ) as $line ) {
		if ( ! preg_match( '/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/', $line, $m ) ) {
			continue;
		}
		$value = trim( $m[2] );
		if ( preg_match( '/^([\'"])(.*)\1$/', $value, $q ) ) {
			$value = $q[2];
		}
		$value = preg_replace_callback(
			'/\$\{([A-Za-z_][A-Za-z0-9_]*)\}/',
			static fn( $ref ) => $_ENV[ $ref[1] ] ?? '',
			$value
		);
		$_ENV[ $m[1] ] = $value;
	}
} )();

$camp_env = static fn( string $key, string $default = '' ): string => (string) ( $_ENV[ $key ] ?? $default );

define( 'DB_NAME', $camp_env( 'DB_NAME' ) );
define( 'DB_USER', $camp_env( 'DB_USER' ) );
define( 'DB_PASSWORD', $camp_env( 'DB_PASSWORD' ) );
define( 'DB_HOST', $camp_env( 'DB_HOST', 'db' ) );
define( 'DB_CHARSET', 'utf8mb4' );
define( 'DB_COLLATE', '' );
$table_prefix = $camp_env( 'DB_PREFIX', 'wp_' );

foreach ( array( 'AUTH_KEY', 'SECURE_AUTH_KEY', 'LOGGED_IN_KEY', 'NONCE_KEY', 'AUTH_SALT', 'SECURE_AUTH_SALT', 'LOGGED_IN_SALT', 'NONCE_SALT' ) as $camp_key ) {
	define( $camp_key, $camp_env( $camp_key ) );
}

define( 'WP_HOME', $camp_env( 'WP_HOME' ) );
define( 'WP_SITEURL', $camp_env( 'WP_SITEURL', $camp_env( 'WP_HOME' ) ) );
define( 'WP_ENVIRONMENT_TYPE', in_array( $camp_env( 'WP_ENV' ), array( 'local', 'development', 'staging', 'production' ), true ) ? $camp_env( 'WP_ENV' ) : 'development' );

if ( $camp_env( 'WP_REDIS_HOST' ) ) {
	define( 'WP_REDIS_HOST', $camp_env( 'WP_REDIS_HOST' ) );
	define( 'WP_REDIS_PORT', (int) $camp_env( 'WP_REDIS_PORT', '6379' ) );
}

define( 'WP_DEBUG', 'production' !== WP_ENVIRONMENT_TYPE );
define( 'WP_DEBUG_LOG', WP_DEBUG );
define( 'WP_DEBUG_DISPLAY', false );
define( 'DISALLOW_FILE_EDIT', true );

// HTTPS is handled in front of nginx; it tells PHP the request was HTTPS.
if ( isset( $_SERVER['HTTP_X_FORWARDED_PROTO'] ) && 'https' === $_SERVER['HTTP_X_FORWARDED_PROTO'] ) {
	$_SERVER['HTTPS'] = 'on';
}

unset( $camp_env, $camp_key );

if ( ! defined( 'ABSPATH' ) ) {
	define( 'ABSPATH', __DIR__ . '/public/' );
}
require_once ABSPATH . 'wp-settings.php';
