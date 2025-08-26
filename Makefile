#Makefile

include ./include.mk

help:
	@echo "$(TAG) will build for $(CI_PROJECT_NAME)"
	@echo "make build    = build docker images"
	@echo "make push     = push image to repository"
	@echo "make deploy   = deploy to target environment"

build-app:
	@echo "build image for $(IMG)/app"
	docker build -t "$(IMG)/app:$(TAG)" \
		-f build-docker/app/Dockerfile .

ifneq ($(TAG), master)
	docker tag "$(IMG)/app:$(TAG)" "$(IMG)/app:testing"
endif

build: build-app
	@echo "done building image for $(CI_PROJECT_NAME)"

push:
	docker push $(IMG)/app:$(TAG)
ifneq ($(TAG), master)
	docker push $(IMG)/app:testing
endif

tag-prod:
	docker tag $(IMG)/app:$(TAG) $(IMG)/app:production
	docker push $(IMG)/app:production

# make deploy testing|master|production
deploy:
	@echo "Deploying to $(ENVIRONMENT) environment..."
	@bash ./build-docker/scripts/deploy.sh \
		'$(INPUT_JSON)' '$(GATEWAY_GQL_URL)' \
		'$(USERNAME)' '$(PASSWORD)' '$(LOGIN_URL)' \
		'$(PRODUCT_ID)' '$(CURRENCY)' '$(SUBSCRIPTION_ID)' '$(ENVIRONMENT)'
