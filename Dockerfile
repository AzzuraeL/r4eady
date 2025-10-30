# Multi-stage Dockerfile for Laravel + Vite app
# Stage 1: build frontend assets
FROM node:18-alpine AS node-builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY resources resources
COPY vite.config.ts tsconfig.json .
RUN npm run build

# Stage 2: install PHP dependencies
FROM composer:2 AS composer
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --prefer-dist --no-progress --no-suggest --optimize-autoloader

# Stage 3: final image
FROM php:8.1-fpm-bullseye
WORKDIR /var/www/html

# System deps
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    libpq-dev \
    libpng-dev \
    libonig-dev \
    && docker-php-ext-install pdo pdo_mysql pdo_pgsql zip

# Copy application files
COPY . /var/www/html

# Copy vendor from composer stage
COPY --from=composer /app/vendor /var/www/html/vendor

# Copy built frontend assets from node stage (Vite outputs to public/build)
COPY --from=node-builder /app/public /var/www/html/public

# Permissions
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache || true

ENV APP_ENV=production
ENV APP_DEBUG=false

EXPOSE 8000

# Entrypoint will run migrations and start artisan serve
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

CMD ["/usr/local/bin/docker-entrypoint.sh"]
