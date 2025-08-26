######################################
#### - do not edit this section - ####

# save system vars
VARS_OLD := $(.VARIABLES)

# gitlab CI vars
CI_REGISTRY          ?= docker-registry.sabay.com
CI_PROJECT_NAMESPACE ?= sabay-cloud-api/web
CI_PROJECT_NAME      ?= landing-page
CI_COMMIT_REF_NAME   ?= master
CI_ENVIRONMENT_NAME  ?= master

# image and tag
TAG=$(CI_COMMIT_REF_NAME)
IMG=$(CI_REGISTRY)/$(CI_PROJECT_NAMESPACE)/$(CI_PROJECT_NAME)

COMPOSE_PROJECT_NAME ?=$(CI_PROJECT_NAME)

# Get environment from command: make deploy [testing|master|production]
ENVIRONMENT := $(strip $(word 2, $(MAKECMDGOALS)))

# Static/global config
NODE_ENV := development

# Environment-specific configuration
ifeq ($(ENVIRONMENT),master)
  # setup
  USERNAME := sabay
  PASSWORD := UxB86fWImCnD3nDF
  CURRENCY := SC
  SUBSCRIPTION_ID := 
  PRODUCT_ID := 65fbada67c5630d9a5893ef1
  DOMAIN := cloud.master.sabay.com
  GATEWAY_GQL_URL := https://gateway.master.sabay.com/graphql
  LOGIN_URL := https://id.master.sabay.com
  # env
  MYSABAY_URL := https://mysabay.master.sabay.com/business
  CLOUD_DOC_API=https://elegant-barberry-1a3.notion.site/ebd/19ffbf65426780838d44f18ecfb58ba6
  CLOUD_DOC_USER_GUIDE := https://inky-fisher-dcb.notion.site/ebd/138af76af09380a2a386d90527979c02
  GATEWAY_GQL_URL := https://gateway.master.sabay.com/graphql

else ifeq ($(ENVIRONMENT),testing)

  # setup
  USERNAME := sabay
  PASSWORD := UxB86fWImCnD3nDF
  CURRENCY := SC
  SUBSCRIPTION_ID := 68a534ef2d30a4d0ea809242
  PRODUCT_ID := 65fd3f9cfca6cdbe03435c6d
  DOMAIN := cloud.testing.sabay.com
  GATEWAY_GQL_URL := https://gateway.testing.sabay.com/graphql
  LOGIN_URL := https://id.testing.sabay.com/
  # env
  MYSABAY_URL := https://mysabay.testing.sabay.com/business
  CLOUD_DOC_API=https://elegant-barberry-1a3.notion.site/ebd/19ffbf65426780838d44f18ecfb58ba6
  CLOUD_DOC_USER_GUIDE := https://inky-fisher-dcb.notion.site/ebd/138af76af09380a2a386d90527979c02
  GATEWAY_GQL_URL := https://gateway.testing.sabay.com/graphql

else ifeq ($(ENVIRONMENT),production)
  # setup
  USERNAME := sabay_developer
  PASSWORD := q1w2e3r41D@2025
  CURRENCY := SG
  SUBSCRIPTION_ID := 6895c59fbaed756ff0591a9e
  PRODUCT_ID := 65e92f432e87f0c896a1a67b
  DOMAIN := cloud.sabay.com
  GATEWAY_GQL_URL := https://gateway.sabay.com/graphql
  LOGIN_URL := https://sso.sabay.com
  # env
  MYSABAY_URL := https://mysabay.com/business
  CLOUD_DOC_API=https://elegant-barberry-1a3.notion.site/ebd/19ffbf65426780838d44f18ecfb58ba6
  CLOUD_DOC_USER_GUIDE := https://inky-fisher-dcb.notion.site/ebd/138af76af09380a2a386d90527979c02
  GATEWAY_GQL_URL := https://gateway.sabay.com/graphql

else
$(error Invalid ENVIRONMENT value "$(ENVIRONMENT)".  Allowed values: testing, master, production. Example: make deploy ENVIRONMENT=testing)
endif

# Stack Information
INPUT_JSON := { \
  "stackName": "$(COMPOSE_PROJECT_NAME)", \
  "deployNow": true, \
  "environments": [], \
  "services": [ \
    { \
      "serviceName": "$(COMPOSE_PROJECT_NAME)", \
      "restartPolicy": { \
        "maxAttempt": 5, \
        "restartWindow": "120s", \
        "delay": "5s", \
        "condition": "NONE" \
      }, \
      "resources": { \
        "memory": 1024, \
        "cpu": 0.5 \
      }, \
      "domainName": "$(DOMAIN)", \
      "port": 80, \
      "image": "$(IMG)/app:$(ENVIRONMENT)", \
      "privateRegistry": { \
        "name": "", \
        "host": "", \
        "username": "", \
        "accessToken": "" \
      }, \
      "entrypoint": "", \
      "mountVolume": [], \
      "environments": [ \
        { "envKey": "NODE_ENV", "envValue": "$(ENVIRONMENT)" }, \
        { "envKey": "MYSABAY_URL", "envValue": "$(MYSABAY_URL)" }, \
        { "envKey": "CLOUD_DOC_API", "envValue": "$(CLOUD_DOC_API)" }, \
        { "envKey": "CLOUD_DOC_USER_GUIDE", "envValue": "$(CLOUD_DOC_USER_GUIDE)" }, \
        { "envKey": "GATEWAY_GQL_URL", "envValue": "$(GATEWAY_GQL_URL)" } \
      ] \
    } \
  ] \
}


