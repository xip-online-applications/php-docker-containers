ARG REPO
ARG PHP_VERSION
FROM ${REPO}:${PHP_VERSION} AS ext

# https://pecl.php.net/package/xdebug
# https://xdebug.org/docs/compat

RUN apt-get update && apt-get install -y git libtool \
  && apt-get clean

RUN curl -fL --output /tmp/pie.phar https://github.com/php/pie/releases/latest/download/pie.phar && mv /tmp/pie.phar /usr/local/bin/pie && chmod +x /usr/local/bin/pie

# TODO: Remove the PHP 8.6 exception once the stable version of Xdebug supports PHP 8.6
RUN php_series="$(php -r 'echo PHP_MAJOR_VERSION, ".", PHP_MINOR_VERSION;')" && \
  if [ "$php_series" -eq "8.6" ]; then \
    MAKE="make -j$(nproc)" pie install xdebug/xdebug:dev-master && \
  else \
    MAKE="make -j$(nproc)" pie install xdebug/xdebug && \
  fi && \
  docker-php-ext-enable xdebug

COPY ext-xdebug.ini /tmp/ext-xdebug.ini

RUN cp `php-config --extension-dir`/xdebug.so /tmp/xdebug.so

# Build the final image with just the files we need
FROM scratch
COPY --from=ext /tmp/xdebug.so /opt/php/extensions/xdebug.so
COPY --from=ext /tmp/ext-xdebug.ini /opt/php/conf.d/ext-xdebug.ini
