.PHONY: init plan apply show destroy

init:
	terraform init

plan:
	terraform plan

apply:
	terraform apply -auto-approve

show:
	terraform show

destroy:
	terraform destroy -auto-approve