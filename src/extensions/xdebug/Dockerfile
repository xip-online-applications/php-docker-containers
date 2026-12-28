ARG REPO
ARG PHP_VERSION
FROM ${REPO}:${PHP_VERSION} AS ext

# https://packagist.org/packages/xdebug/xdebug
# https://xdebug.org/docs/compat

# TODO: Remove the PHP 8.6 exception once the stable version of Xdebug supports PHP 8.6
RUN php_series="$(php -r 'echo PHP_MAJOR_VERSION, ".", PHP_MINOR_VERSION;')" && \
  if [ "$php_series" = "8.6" ]; then \
    MAKE="make -j$(nproc)" pie install --no-interaction xdebug/xdebug:dev-master; \
  else \
    MAKE="make -j$(nproc)" pie install --no-interaction xdebug/xdebug; \
  fi && \
  docker-php-ext-enable xdebug

COPY ext-xdebug.ini /tmp/ext-xdebug.ini

RUN cp `php-config --extension-dir`/xdebug.so /tmp/xdebug.so

# Build the final image with just the files we need
FROM scratch
COPY --from=ext /tmp/xdebug.so /opt/php/extensions/xdebug.so
COPY --from=ext /tmp/ext-xdebug.ini /opt/php/conf.d/ext-xdebug.ini
