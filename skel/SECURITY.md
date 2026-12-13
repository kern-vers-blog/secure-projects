# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

We take security seriously. If you discover a security vulnerability, please report it responsibly.

### How to Report

1. **Do not** create a public GitHub issue
2. Email your findings to: human@kern-vers.cloud
3. Include the following information:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- We will acknowledge receipt within 48 hours
- We will provide a detailed response within 5 business days
- We will keep you informed of the progress

## Security Practices

This project follows secure development practices:

- Input validation using Pydantic models
- Type hints for security boundary enforcement
- No sensitive data in logs
- Secure defaults for configurations
- Regular dependency updates

## Security Checklist

See [`SECURITY_CHECKLIST.md`](SECURITY_CHECKLIST.md) for the development security checklist.

## Known Limitations

None at this time.

## Security Updates

Security updates will be announced via:
- GitHub releases
- Security advisories
- Email notifications (if subscribed)