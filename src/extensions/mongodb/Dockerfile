ARG REPO
ARG PHP_VERSION
FROM ${REPO}:${PHP_VERSION} AS ext

RUN apt-get update \
  && apt-get install -y libssl-dev \
  && apt-get clean

# https://packagist.org/packages/mongodb/mongodb-extension

# PIE looks up the release of this extension through the GitHub API, which allows only 60 calls per
# hour without a token. Only the download gets the token; the build runs third-party code without it.
RUN --mount=type=secret,id=composer_auth,env=COMPOSER_AUTH \
  pie download --no-interaction mongodb/mongodb-extension

RUN cd ~/.pie/php*/vendor/mongodb/mongodb-extension/mongodb-*/ \
  && phpize \
  && ./configure \
  && make -j"$(nproc)" \
  && make install \
  && test -f "$(php-config --extension-dir)/mongodb.so" \
  && docker-php-ext-enable mongodb

RUN mkdir -p /tmp/extensions /tmp/conf.d
RUN cp $(php-config --extension-dir)/mongodb.so /tmp/extensions/mongodb.so && \
  cp /usr/local/etc/php/conf.d/docker-php-ext-mongodb.ini /tmp/conf.d/ext-mongodb.ini && \
  sed -i 's|extension=mongodb|extension=/opt/php/extensions/mongodb.so|g' /tmp/conf.d/ext-mongodb.ini

FROM scratch
COPY --from=ext /tmp/extensions/ /opt/php/extensions/
COPY --from=ext /tmp/conf.d/ /opt/php/conf.d/
