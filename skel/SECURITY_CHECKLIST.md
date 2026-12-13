# Security Checklist

This checklist ensures security best practices are followed during development.

## Before Code Commit

- [ ] Input validation implemented (Pydantic models)
- [ ] Type hints added for all functions
- [ ] No sensitive data in logs (passwords, tokens, PII)
- [ ] Error messages don't leak implementation details
- [ ] SQL/NoSQL injection prevention (parameterized queries)
- [ ] XSS prevention (output sanitization)
- [ ] CSRF protection (for web endpoints)

## Before Pull Request

- [ ] Security tests added/updated
- [ ] Code review includes security check
- [ ] Dependencies updated (no known vulnerabilities)
- [ ] Documentation updated (security considerations)
- [ ] API documentation complete

## Before Release

- [ ] Security audit completed
- [ ] Penetration testing performed
- [ ] Security checklist reviewed
- [ ] Incident response plan documented
- [ ] Security contacts updated

## Ongoing Maintenance

- [ ] Dependencies updated monthly
- [ ] Security patches applied within 48 hours
- [ ] Security review quarterly
- [ ] Security training for team members