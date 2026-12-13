# Makefile for Python Project

.PHONY: help install test lint type-check format clean build publish

help:
	@echo "Available commands:"
	@echo "  install     Install dependencies"
	@echo "  test        Run tests"
	@echo "  lint        Run linter"
	@echo "  type-check  Run type checker"
	@echo "  format      Format code"
	@echo "  clean       Clean up artifacts"
	@echo "  build       Build package"
	@echo "  publish     Publish to PyPI"

install:
	uv sync

test:
	uv run pytest

test-cov:
	uv run pytest --cov=. --cov-report=term-missing --cov-report=html

lint:
	uv run ruff check .

lint-fix:
	uv run ruff check . --fix

type-check:
	uv run mypy .

format:
	uv run ruff format .

format-check:
	uv run ruff format . --check

clean:
	rm -rf __pycache__ .pytest_cache .coverage htmlcov .mypy_cache .ruff_cache
	rm -rf build dist *.egg-info

build:
	uv build

publish:
	uv publish