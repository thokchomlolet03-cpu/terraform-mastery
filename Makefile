.PHONY: verify validate content labs provider

verify: validate labs provider

validate:
	./scripts/check_curriculum.sh
	./scripts/validate.sh

content:
	./scripts/check_curriculum.sh

labs:
	cd 10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture && ./verify_all.sh

provider:
	cd 11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider && ./verify.sh
