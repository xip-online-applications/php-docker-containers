ARG REPO
ARG PHP_VERSION
FROM ${REPO}:${PHP_VERSION} AS ext

RUN apt-get update \
  && apt-get install -y build-essential git libsasl2-dev libssl-dev zlib1g-dev \
  && apt-get clean

# https://packagist.org/packages/rdkafka/rdkafka
# https://github.com/confluentinc/librdkafka/releases

WORKDIR /tmp

RUN git clone --depth 1 https://github.com/confluentinc/librdkafka.git

WORKDIR /tmp/librdkafka

# TODO: Remove the PHP 8.6 exception once the stable version of rdkafka supports PHP 8.6
RUN ./configure \
  && make -j$(nproc) \
  && make install \
  && php_series=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;') \
  && if [ "$php_series" = "8.6" ]; then \
       MAKE="make -j$(nproc)" pie install --no-interaction rdkafka/rdkafka:7.x-dev; \
     else \
       MAKE="make -j$(nproc)" pie install --no-interaction rdkafka/rdkafka; \
     fi \
  && docker-php-ext-enable rdkafka

RUN mkdir -p /tmp/extensions /tmp/conf.d
RUN mv `php-config --extension-dir`/rdkafka.so /tmp/extensions/rdkafka.so

COPY ext-rdkafka.ini /tmp/conf.d/ext-rdkafka.ini

USER root
RUN rm -rf /tmp/librdkafka/*
RUN mkdir -p /tmp/lib64
RUN cp `find /usr/local/lib -name "librdkafka.so*"` /tmp/lib64/

FROM scratch
COPY --from=ext /tmp/extensions/ /opt/php/extensions/
COPY --from=ext /tmp/conf.d /opt/php/conf.d/
COPY --from=ext /tmp/lib64 /opt/php/lib64/
