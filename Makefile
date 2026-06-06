PROJECT_SKILLS_DIR := $(shell pwd)/.claude/skills

.PHONY: install install-project install-global install-claude install-codex

install-project:
	CLAUDE_SKILLS_DIR=$(PROJECT_SKILLS_DIR) ./install.sh --claude

install: install-global

install-global: install-codex install-claude

install-claude:
	./install.sh --claude

install-codex:
	./install.sh --codex
