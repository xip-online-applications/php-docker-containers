ARG REPO
ARG REPO_BUILD
ARG RELEASE_TAG
ARG ARCH_SUFFIX=""

FROM ${REPO}:${RELEASE_TAG}${ARCH_SUFFIX} AS base

FROM ${REPO_BUILD}:${RELEASE_TAG}-fpm${ARCH_SUFFIX}

LABEL org.opencontainers.image.source="https://github.com/xip-online-applications/php-docker-containers"
LABEL org.opencontainers.image.description="XIP Docker containers: PHP-FPM container"
LABEL org.opencontainers.image.licenses="MIT"

EXPOSE 9000

ENV TM_PHP_BIN_DIR=/opt/bin
ENV TM_PHP_CONF_DIR=/opt/php/conf.d
ENV TM_PHP_EXTENSION_DIR=/opt/php/extensions
ENV TM_PHP_LIB_DIR=/opt/php/lib64

ENV PHP_INI_SCAN_DIR=$TM_PHP_CONF_DIR:/usr/local/etc/php/conf.d
ENV PATH=$PATH:$TM_PHP_BIN_DIR
ENV LD_LIBRARY_PATH=$TM_PHP_LIB_DIR
ENV SAXONC_HOME=$TM_PHP_LIB_DIR
ENV MAGICK_CONFIGURE_PATH=/opt/share/ImageMagick-7
ENV MAGICK_CODER_MODULE_PATH=/opt/lib/im-coders

RUN echo $TM_PHP_LIB_DIR >> /etc/ld.so.conf.d/php.conf \
    && mkdir -p \
      $TM_PHP_BIN_DIR \
      $TM_PHP_CONF_DIR \
      $TM_PHP_EXTENSION_DIR \
      $TM_PHP_LIB_DIR \
    && apt-get update && apt-get install -y \
      git zip unzip openssl bash libc6 supervisor jq fontconfig fonts-noto-color-emoji libtool \
    && apt-get clean

RUN curl -fL --output /tmp/pie.phar https://github.com/php/pie/releases/latest/download/pie.phar && mv /tmp/pie.phar /usr/local/bin/pie && chmod +x /usr/local/bin/pie

RUN tee /etc/supervisor/supervisord.conf > /dev/null <<EOT
[unix_http_server]
file=/tmp/supervisor.sock
chmod=0700
username=henkdevries
password=beter5indehand
[supervisord]
nodaemon=true
logfile=/dev/stdout
logfile_maxbytes=0
pidfile=/tmp/supervisord.pid
[rpcinterface:supervisor]
supervisor.rpcinterface_factory = supervisor.rpcinterface:make_main_rpcinterface
[supervisorctl]
serverurl=unix:///tmp/supervisor.sock
[include]
files = /etc/supervisor/conf.d/*.conf
EOT

RUN ln -s /usr/bin/supervisord /opt/bin/supervisord

COPY --from=base /usr/local/etc/php/php.ini /usr/local/etc/php/php.ini
COPY --from=base /opt /opt

#TODO: Remove this php.ini append after PHP 8.3 is EOL (so after January 2028)
RUN if [ "$(php -r 'echo PHP_VERSION_ID;')" -lt 80400 ]; then \
      sed -i \
        -e '/^session\.sid_length[[:space:]]*=/d' \
        -e '/^session\.sid_bits_per_character[[:space:]]*=/d' \
        -e '/^\[Session\]$/a\session.sid_length = 26\nsession.sid_bits_per_character = 5' \
        /usr/local/etc/php/php.ini; \
    fi

COPY www.conf /usr/local/etc/php-fpm.d/xiponlineapplications.conf

WORKDIR /var/www/application
RUN chown -R www-data:www-data /var/www
USER www-data
