# Create Secure Project

A secure project scaffolding system for Python FastAPI applications with Unix-level security controls.

## Overview

This project provides tools to create secure, production-ready project directories with proper Unix group-based access control, ACLs, and a standardized skeleton structure for Python development.

## Why This Exists

Standard project templates often lack proper Unix security controls. This system addresses that by:

1. **Unix Group Security**: Each project gets its own system group with setgid directories ensuring all files inherit the correct group ownership
2. **ACL Enforcement**: Default ACLs guarantee group members always have read/write access to new files
3. **Standardized Skeleton**: Consistent project structure with security-first configuration

## Scripts

### [`scripts/create-project-base.sh`](scripts/create-project-base.sh)

**Purpose**: Establishes the foundational directory structure and `devs` group for all projects.

**Why it exists**: Before creating individual projects, you need a secure base directory with proper group ownership. This script:
- Creates the `devs` system group (if it doesn't exist)
- Sets up the base directory with `2770` permissions (setgid + rwx for owner/group, none for others)
- Configures default ACLs so new files/directories inherit group access

**Usage**:
```bash
sudo ./scripts/create-project-base.sh /opt/projects
```

### [`scripts/create-secure-project.sh`](scripts/create-secure-project.sh)

**Purpose**: Creates a new secure project directory with group-based access control.

**Why it exists**: This is the main project creation tool. It:
- Creates a Unix group named after the project (e.g., `myproject`)
- Sets up the project directory with `2770` permissions
- Copies the skeleton structure from `skel/`
- Adds specified users to the project group
- Configures default ACLs for group read/write access

**Usage**:
```bash
# Comma-separated users
sudo ./scripts/create-secure-project.sh myproject alice,bob,carol

# Space-separated users
sudo ./scripts/create-secure-project.sh myproject alice bob carol
```

**Security features**:
- Project directories are only accessible by root and project group members
- New files automatically inherit group ownership via setgid
- Default ACLs ensure group members can always read/write new files

### [`scripts/archive-secure-project.sh`](scripts/archive-secure-project.sh)

**Purpose**: Archives a project, removes users from the group, and deletes the group.

**Why it exists**: When a project is complete or no longer needed, this script:
- Moves the project directory to an archive location
- Removes all users from the project group
- Deletes the project group entirely
- Optionally compresses the archive

**Usage**:
```bash
# Archive without compression
sudo ./scripts/archive-secure-project.sh myproject

# Archive with compression
sudo ./scripts/archive-secure-project.sh myproject --compress
```

## The `skel/` Directory

The skeleton directory contains the template structure copied to new projects. Each file serves a specific purpose:

### Configuration Files

| File | Purpose |
|------|---------|
| [`pyproject.toml`](skel/pyproject.toml) | Project metadata, dependencies, and tool configuration (pytest, mypy, ruff) |
| [`Makefile`](skel/Makefile) | Standardized development commands (test, lint, type-check, format, build) |
| [`.pre-commit-config.yaml`](skel/.pre-commit-config.yaml) | Pre-commit hooks for code quality (trailing whitespace, ruff, mypy) |
| [`.mypy.ini`](skel/.mypy.ini) | Strict mypy type checking configuration |
| [`pytest.ini`](skel/pytest.ini) | pytest configuration with coverage reporting |

### Documentation Files

| File | Purpose |
|------|---------|
| [`README.md`](skel/README.md) | Project overview and quick start guide |
| [`AGENTS.md`](skel/AGENTS.md) | AI assistant rules and project architecture guidelines |
| [`CONTRIBUTING.md`](skel/CONTRIBUTING.md) | Contribution guidelines and development workflow |
| [`SECURITY.md`](skel/SECURITY.md) | Security policy and vulnerability reporting |
| [`SECURITY_CHECKLIST.md`](skel/SECURITY_CHECKLIST.md) | Development security checklist |

### Environment & Git

| File | Purpose |
|------|---------|
| [`.env.example`](skel/.env.example) | Environment variable template (not committed to git) |
| [`.gitignore`](skel/.gitignore) | Git ignore patterns for Python, IDE, and tooling artifacts |

## Technology Stack

The skeleton is configured for:

- **Python 3.14+**
- **FastAPI** for HTTP services
- **Pydantic** for input validation
- **uv** for dependency management
- **pytest** with coverage for testing
- **mypy** for type checking
- **ruff** for linting and formatting

## Security Considerations

1. **Group-based access**: Projects use Unix groups for access control
2. **setgid directories**: New files inherit group ownership
3. **ACL enforcement**: Default ACLs ensure group members always have access
4. **No sensitive data**: `.env` files are gitignored; `.env.example` provides template
5. **Security-first configuration**: Strict mypy, ruff, and pre-commit rules

## Workflow

1. **Setup**: Run `create-project-base.sh` once to establish the base directory
2. **Create project**: Run `create-secure-project.sh <name> [users]` for each project
3. **Develop**: Project members work with proper group access
4. **Archive**: When complete, run `archive-secure-project.sh` to secure the project

## Requirements

- Linux with `groupadd`, `usermod`, `setfacl`, `getent` (standard on most distributions)
- Root access (or sudo) for group and permission management
- `tar` for compression (when using `--compress` flag)
