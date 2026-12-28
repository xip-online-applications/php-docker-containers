ARG REPO
ARG PHP_VERSION
FROM ${REPO}:${PHP_VERSION} AS ext

RUN apt-get update && apt-get install -y git libtool && apt-get clean

RUN curl -fL --output /tmp/pie.phar https://github.com/php/pie/releases/latest/download/pie.phar && mv /tmp/pie.phar /usr/local/bin/pie && chmod +x /usr/local/bin/pie

# https://pecl.php.net/package/pcov

# TODO: Remove the PHP 8.6 exception once the stable version of pcov supports PHP 8.6
RUN php_series=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;') && \
  if [ "$php_series" -eq "8.6" ]; then \
    MAKE="make -j$(nproc)" pie install pecl/pcov:dev-develop \
  else \
    MAKE="make -j$(nproc)" pie install pecl/pcov \
  fi

COPY ext-pcov.ini /tmp/ext-pcov.ini

RUN cp `php-config --extension-dir`/pcov.so /tmp/pcov.so

# Build the final image with just the files we need
FROM scratch
COPY --from=ext /tmp/pcov.so /opt/php/extensions/pcov.so
COPY --from=ext /tmp/ext-pcov.ini /opt/php/conf.d/ext-pcov.ini
