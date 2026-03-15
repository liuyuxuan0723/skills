SKILLS_SRC := $(shell pwd)/skills
PROJECT_SKILLS_DIR := $(shell pwd)/.claude/skills
GLOBAL_SKILLS_DIR := $(HOME)/.claude/skills

.PHONY: install-project install-global

install-project:
	mkdir -p $(PROJECT_SKILLS_DIR)
	cp -r $(SKILLS_SRC)/. $(PROJECT_SKILLS_DIR)/
	@echo "Skills installed to $(PROJECT_SKILLS_DIR)"

install-global:
	mkdir -p $(GLOBAL_SKILLS_DIR)
	cp -r $(SKILLS_SRC)/. $(GLOBAL_SKILLS_DIR)/
	@echo "Skills installed to $(GLOBAL_SKILLS_DIR)"
