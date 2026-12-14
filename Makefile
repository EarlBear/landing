# earlbear-landing: a published mirror of sad-sandbox's landing page (see CLAUDE.md).
# The only targets here are the repo's own checks.

.PHONY: help install-hooks secret-scan-ci

help:  ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  %-16s %s\n", $$1, $$2}'

install-hooks:  ## Point git at the committed hooks (.githooks: the gitleaks pre-commit scan); once per clone
	@git config core.hooksPath .githooks && echo "hooks: core.hooksPath = .githooks (pre-commit secret scan on)"

# The GitHub check (.github/workflows/secret-scan.yml) runs this target; scripts/secret-scan-ci.sh
# does the scan and says at its top what it scans and what it can't stop. BASE=all scans every
# commit. Only a BASE typed on the command line counts, so a BASE left in the shell's environment
# can't change what is scanned. It reaches the script unexpanded, as an environment value, never as
# make or shell text. (make passes every variable typed on the command line to each recipe's
# environment, expanding it on the way; unexport stops that for BASE.)
unexport BASE
secret-scan-ci: export SECRET_SCAN_BASE = $(if $(filter command line,$(origin BASE)),$(value BASE))
secret-scan-ci: ## Scan the commits after BASE for secrets, as the GitHub check does (BASE defaults to origin/main)
	@sh scripts/secret-scan-ci.sh "$$SECRET_SCAN_BASE"
