# Gunakan base image Ubuntu 24.04
FROM ubuntu:24.04

# Set environment variable untuk non-interactive installation
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies dan repository ondrej/php
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    software-properties-common \
    ca-certificates \
    gnupg \
    curl && \
    add-apt-repository ppa:ondrej/php -y && \
    apt-get update

# Install PHP-FPM dan extensions
RUN apt-get install -y --no-install-recommends \
    php8.3-fpm \
    php8.3-cli \
    php8.3-common \
    php8.3-curl \
    php8.3-mbstring \
    php8.3-xml \
    php8.3-zip \
    php8.3-bcmath \
    php8.3-pgsql \
    php8.3-gd \
    php8.3-intl \
    php8.3-readline \
    php8.3-soap \
    php8.3-xsl \
    php8.3-zstd \
    php8.3-redis && \
    # Install Caddy server
    apt-get install -y --no-install-recommends \
    debian-keyring \
    debian-archive-keyring \
    apt-transport-https && \
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg && \
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | tee /etc/apt/sources.list.d/caddy-stable.list && \
    apt-get update && \
    apt-get install -y caddy 

    # Copy konfigurasi
COPY php/php-fpm.conf /etc/php/8.3/fpm/php-fpm.conf
COPY php/www.conf /etc/php/8.3/fpm/pool.d/www.conf

# Expose port
EXPOSE 80 443

# Health check
#HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
#    CMD curl -f http://localhost/ || exit 1

# Clean up untuk mengurangi ukuran image
RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /var/cache/apt/* && \
    mkdir /app && \
    mkdir -p /var/log/caddy && \
    chown -R ubuntu:ubuntu /var/log/caddy && \
    mkdir -p /var/run/php && chown ubuntu:ubuntu /var/run/php

# Reset environment variable
ENV DEBIAN_FRONTEND=

# Set working directory
WORKDIR /app

# Buat symbolic link untuk log ke stdout/stderr
RUN ln -sf /dev/stdout /var/log/php8.3-fpm.log && \
    ln -sf /dev/stdout /var/log/php8.3-fpm.access.log && \
    ln -sf /dev/stderr /var/log/php8.3-fpm.error.log && \
    ln -sf /dev/stderr /var/log/php8.3-fpm.slow.log

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER ubuntu

# Command untuk menjalankan Caddy dan PHP-FPM
ENTRYPOINT ["/entrypoint.sh"]
