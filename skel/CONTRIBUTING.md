# Contributing Guidelines

Thank you for your interest in contributing to this project!

## Getting Started

1. Fork the repository
2. Create a branch for your feature/fix: `git checkout -b feature/your-feature-name`
3. Make your changes
4. Run tests: `uv run pytest`
5. Submit a pull request

## Development Setup

```bash
# Install dependencies
uv sync

# Run pre-commit hooks manually
pre-commit run --all-files
```

## Code Style

- Follow PEP 8 style guidelines
- Use type hints for all function signatures
- Keep functions focused on a single responsibility
- Prefer composition over inheritance

## Testing

- Test all new functionality
- Maintain or improve test coverage
- Include edge cases and error conditions

## Documentation

- Update documentation for new features
- Document all public APIs with docstrings
- Update `README.md` if needed

## Pull Request Process

1. Update `README.md` or documentation as needed
2. Add tests for new functionality
3. Ensure all checks pass
4. Wait for code review
5. Address review comments
6. Merge when approved

## Commit Messages

Use conventional commit format:
- `feat: Add new feature`
- `fix: Fix bug`
- `docs: Update documentation`
- `style: Code style changes (formatting, etc.)`
- `refactor: Code refactoring`
- `test: Add or update tests`
- `chore: Maintenance tasks`

## Questions?

Open an issue or contact the maintainers.