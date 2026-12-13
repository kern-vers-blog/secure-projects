# Project Instructions

## Architecture

- Python 3.14
- FastAPI for HTTP services
- Pydantic for input validation
- Prefer simple, maintainable solutions; use dataclasses over Pydantic for internal data structures
- Avoid unnecessary abstractions
- Seperation of concerns, Security boundries and Protocols
- bootstrap with dependency injection over singeltons
- Use uv for dependency management
- Follow existing project conventions
- Preserve existing interfaces
- Prefer incremental changes over rewrites
- Do not introduce new dependencies without documented justification

## Testing

- Achieve minimum 80% code coverage for new features
- Test edge cases and error conditions
- Include security-focused tests (input validation, authentication, authorization)
- Use parametrized tests for data-driven scenarios


## Documentation

- Use Markdown
- Document all public APIs with docstrings
- Include security considerations in architecture documentation
- Update documentation when changing interfaces
- Use Mermaid for sequence diagrams in addition to architecture diagrams
- Add Clarification of Why/Purpose of code


## AI Interaction

- Inspect existing code before suggesting changes
- Explain significant architectural decisions
- Ask before making major structural changes
- Prefer focused changes over broad refactoring

## Security

- Validate all user input using Pydantic models
- Never log sensitive data (passwords, tokens, PII)
- Use type hints consistently for security boundary enforcement
- Implement proper error handling that doesn't leak implementation details
- Use secure defaults for all configurations
- Sanitize all output to prevent injection attacks

## Code Quality

- Follow PEP 8 style guidelines
- Use type hints for all function signatures
- Keep functions focused on a single responsibility
- Prefer composition over inheritance
- Use meaningful names that describe purpose

