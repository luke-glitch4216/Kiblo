# DEVELOPMENT image. Do not use in production (php artisan serve, no web server).
FROM php:8.3-cli-alpine

# Extensions required by Laravel and Filament (intl, zip) + MySQL driver.
COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_mysql intl zip bcmath

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Non-root user with the host's UID/GID, to avoid root-owned files.
ARG HOST_UID=1000
ARG HOST_GID=1000
RUN addgroup -g "${HOST_GID}" app \
 && adduser -D -u "${HOST_UID}" -G app app

WORKDIR /var/www/html
USER app

EXPOSE 8000
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
