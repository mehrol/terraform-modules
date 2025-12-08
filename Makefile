# ------------------------------
# Terraform Makefile
# ------------------------------

# Default environment (can be overridden: make plan ENV=qa)
ENV ?= dev

# Secrets (must already be set in the environment)
export AWS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY

# Paths
# TF_DIR         := terraform
TFVARS_DIR     := backend_config/$(ENV)
BACKEND_CONFIG := $(TFVARS_DIR)/$(ENV)_backend.hcl
TFVARS_FILE    := tfvars/env.tfvars

# Terraform wrapper
TF := terraform

# ------------------------------
# Commands
# ------------------------------

.PHONY: init plan apply destroy show fmt validate clean

init:
	@echo "Initializing Terraform with backend for $(ENV)..."
	$(TF) init -reconfigure -backend-config=$(BACKEND_CONFIG)

plan: init
	@echo "Planning deployment for $(ENV)..."
	$(TF) plan -var-file=$(TFVARS_FILE)

apply: init
	@echo "Applying deployment for $(ENV)..."
	$(TF) apply -var-file=$(TFVARS_FILE) -auto-approve

destroy: init
	@echo "Destroying deployment for $(ENV)..."
	$(TF) destroy -var-file=$(TFVARS_FILE) -auto-approve

show:
	$(TF) show

fmt:
	$(TF) fmt -recursive

validate:
	$(TF) validate

clean:
	@echo "Cleaning up local .terraform cache..."
	rm -rf $(TF_DIR)/.terraform $(TF_DIR)/.terraform.lock.hcl
