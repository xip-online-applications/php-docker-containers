include ../../common.Makefile
.PHONY: build ext-%

build: ext-amqp ext-apcu ext-bcmath ext-composer ext-curl ext-datadog ext-deepclone ext-gd ext-imagick ext-intl ext-mbstring ext-mongodb ext-mysql ext-opcache ext-opentelemetry ext-pcntl ext-pcov ext-pgsql ext-rdkafka ext-redis ext-saxonc ext-soap ext-sockets ext-xdebug ext-xml ext-xsl ext-zip
	echo "Done building all extensions..."

ext-%:
	cd $* ; $(MAKE) build RELEASE=$(RELEASE) REPO=$(REPO) REPO_BASE=$(REPO_BASE)

dev-ext-%:
	cd $* ; $(MAKE) build-$(DEV_BUILD_VERSION) RELEASE=$(RELEASE) REPO=$(REPO) REPO_BASE=$(REPO_BASE)

ext-manifest-%:
	cd $* ; $(MAKE) manifest RELEASE=$(RELEASE) REPO=$(REPO) REPO_BASE=$(REPO_BASE)

dev-ext-manifest-%:
	cd $* ; $(MAKE) manifest-$(DEV_BUILD_VERSION) RELEASE=$(RELEASE) REPO=$(REPO) REPO_BASE=$(REPO_BASE)
