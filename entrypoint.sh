#!/bin/bash
echo "Starting PHP-FPM with stdout/stderr logging..."
echo "PHP-FPM configuration test:"
php-fpm8.3 -t

echo "Starting PHP-FPM in foreground..."
php-fpm8.3 -F -O -R &

echo "Starting Caddy ..."
caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
