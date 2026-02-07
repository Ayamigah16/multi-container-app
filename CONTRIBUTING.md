# 📝 Contributing to Multi-Container App

Thank you for considering contributing to this project! This document provides guidelines and information for contributors.

## 🎯 Project Goals

This project aims to demonstrate:
- Best practices in container security
- DevSecOps implementation
- Infrastructure as Code
- Comprehensive documentation
- Automated testing and deployment

## 🤝 How to Contribute

### Types of Contributions

We welcome contributions in the following areas:

1. **Security Enhancements**
   - Additional security controls
   - Vulnerability fixes
   - Security documentation improvements

2. **Feature Additions**
   - New API endpoints
   - Additional functionality
   - Performance improvements

3. **Documentation**
   - Fixing typos or errors
   - Adding examples
   - Improving clarity
   - Translating documentation

4. **Testing**
   - Adding test cases
   - Improving test coverage
   - Performance testing

5. **Infrastructure**
   - Terraform improvements
   - CI/CD enhancements
   - Monitoring and logging

## 🔀 Development Workflow

### 1. Fork and Clone

```bash
# Fork the repository on GitHub, then:
git clone https://github.com/YOUR_USERNAME/multi-container-app.git
cd multi-container-app
git remote add upstream https://github.com/ORIGINAL_OWNER/multi-container-app.git
```

### 2. Create a Branch

```bash
# Create a feature branch
git checkout -b feature/your-feature-name

# Or for bug fixes
git checkout -b bugfix/issue-description

# Or for documentation
git checkout -b docs/what-you-are-documenting
```

### 3. Make Your Changes

```bash
# Make your changes
nano web/app.py

# Test your changes locally
./deploy.sh
./test.sh
./security-scan.sh

# Ensure everything works
docker compose ps
docker compose logs
```

### 4. Commit Your Changes

```bash
# Stage your changes
git add .

# Commit with a descriptive message
git commit -m "feat: add new user update endpoint

- Add PUT /users/:id endpoint
- Add input validation
- Add tests for update functionality
- Update API documentation"
```

#### Commit Message Guidelines

Follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code style changes (formatting, etc.)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks
- `security:` - Security-related changes

Examples:
```
feat: add PostgreSQL support as alternative database
fix: resolve MySQL connection timeout issue
docs: add Kubernetes deployment guide
security: update base image to address CVE-2024-1234
```

### 5. Push and Create Pull Request

```bash
# Push to your fork
git push origin feature/your-feature-name

# Go to GitHub and create a Pull Request
```

## ✅ Pull Request Guidelines

### Before Submitting

Ensure your PR meets these criteria:

- [ ] Code follows project style and conventions
- [ ] All tests pass: `./test.sh`
- [ ] No security vulnerabilities: `./security-scan.sh`
- [ ] Documentation is updated (if applicable)
- [ ] Commit messages follow conventions
- [ ] PR description clearly explains changes

### PR Description Template

```markdown
## Description
Brief description of what this PR does.

## Type of Change
- [ ] Bug fix (non-breaking change that fixes an issue)
- [ ] New feature (non-breaking change that adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to not work as expected)
- [ ] Documentation update
- [ ] Security fix

## Testing
Describe the tests you ran and how to reproduce:
- [ ] Tested locally with ./deploy.sh
- [ ] All tests pass (./test.sh)
- [ ] Security scan passes (./security-scan.sh)
- [ ] Manual testing performed

## Screenshots (if applicable)
Add screenshots to help explain your changes.

## Checklist
- [ ] My code follows the project's code style
- [ ] I have performed a self-review
- [ ] I have commented my code where necessary
- [ ] I have updated the documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix is effective or feature works
- [ ] New and existing tests pass locally
```

## 🎨 Code Style Guidelines

### Python (Flask App)

- Follow [PEP 8](https://pep8.org/) style guide
- Use 4 spaces for indentation
- Maximum line length: 100 characters
- Use descriptive variable names
- Add docstrings to functions

Example:
```python
def get_user_by_id(user_id: int) -> dict:
    """
    Retrieve a user from the database by ID.
    
    Args:
        user_id (int): The user's unique identifier
        
    Returns:
        dict: User data or None if not found
    """
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))
        return cursor.fetchone()
    finally:
        if conn:
            conn.close()
```

### Docker

- Use multi-stage builds
- Pin version tags
- Run as non-root user
- Add health checks
- Include comments

### Shell Scripts

- Use `#!/bin/bash` shebang
- Add error handling (`set -e`)
- Use color coding for output
- Include help messages
- Add usage examples

### SQL

- Use uppercase for SQL keywords
- Parameterize queries
- Add comments for complex queries
- Follow least privilege principles

## 🧪 Testing Requirements

### Running Tests

```bash
# Run all tests
./test.sh

# Run security scan
./security-scan.sh

# Manual testing
./deploy.sh
curl http://localhost:5000/health
```

### Adding New Tests

Add tests to `test.sh`:

```bash
# Test new endpoint
test_endpoint "$BASE_URL/new-endpoint" "New endpoint description"
```

### Test Coverage

Aim for:
- All API endpoints tested
- Happy path and error cases
- Database operations validated
- Security controls verified

## 🔒 Security Guidelines

### Security Requirements

- **No secrets in code** - Use environment variables
- **Input validation** - Validate all user input
- **Parameterized queries** - Prevent SQL injection
- **Least privilege** - Minimal permissions everywhere
- **Secure defaults** - Security-first configuration

### Security Checklist

Before submitting security-related changes:

- [ ] No hardcoded credentials
- [ ] Secrets not in git history
- [ ] Input validation implemented
- [ ] SQL injection prevention
- [ ] XSS prevention (if applicable)
- [ ] CSRF protection (if applicable)
- [ ] Security scan passes
- [ ] Vulnerabilities documented and fixed

### Reporting Security Issues

**DO NOT** open a public issue for security vulnerabilities.

Instead:
1. Email: security@example.com
2. Include: Detailed description and reproduction steps
3. Allow 90 days for fix before public disclosure

## 📚 Documentation Standards

### Documentation Requirements

- Update README.md for feature changes
- Update SECURITY.md for security changes
- Add examples for new functionality
- Include troubleshooting steps

### Documentation Style

- Use clear, concise language
- Include code examples
- Add screenshots where helpful
- Link related documentation
- Keep formatting consistent

## 🏗️ Infrastructure Changes

### Terraform

- Test changes: `terraform plan`
- Use variables for configuration
- Add comments
- Update documentation

### CI/CD

- Test workflow locally if possible
- Don't break existing workflows
- Add status checks
- Document new actions

## 🐛 Bug Reports

### Creating a Bug Report

Use this template:

```markdown
**Describe the bug**
A clear description of what the bug is.

**To Reproduce**
Steps to reproduce:
1. Run command '...'
2. Access endpoint '...'
3. See error

**Expected behavior**
What you expected to happen.

**Actual behavior**
What actually happened.

**Screenshots**
If applicable, add screenshots.

**Environment**
- OS: [e.g., Amazon Linux 2]
- Docker version: [e.g., 25.0.0]
- Docker Compose version: [e.g., 2.24.0]

**Additional context**
Any other context about the problem.
```

## 💡 Feature Requests

### Proposing New Features

Use this template:

```markdown
**Is your feature request related to a problem?**
A clear description of the problem.

**Describe the solution you'd like**
A clear description of what you want to happen.

**Describe alternatives you've considered**
Other solutions you've thought about.

**Additional context**
Any other context or screenshots.
```

## 🎯 Development Environment Setup

### Prerequisites

```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install development tools
sudo yum install git make -y  # or apt-get for Debian/Ubuntu
```

### Local Development

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/multi-container-app.git
cd multi-container-app

# Create .env file
cp .env.example .env

# Start development environment
./deploy.sh

# Make changes and test
# Edit files...
./test.sh

# View logs
docker compose logs -f
```

## 📋 Code Review Process

### What to Expect

1. **Initial Review** (1-3 days)
   - Automated checks run
   - Maintainer reviews code
   - Feedback provided

2. **Revisions** (as needed)
   - Address feedback
   - Update PR
   - Re-review

3. **Approval & Merge**
   - All checks pass
   - Maintainer approval
   - Merge to main

### Review Criteria

Reviewers will check:
- Code quality and style
- Test coverage
- Documentation updates
- Security implications
- Performance impact
- Breaking changes

## 🌟 Recognition

Contributors will be:
- Listed in CONTRIBUTORS.md
- Mentioned in release notes
- Credited in commit messages

## 📞 Getting Help

- **Questions**: Open a GitHub Discussion
- **Bugs**: Open a GitHub Issue
- **Security**: Email security@example.com
- **Chat**: Join our Slack/Discord (if available)

## 📜 Code of Conduct

### Our Pledge

We pledge to make participation in our project a harassment-free experience for everyone.

### Our Standards

**Positive behavior:**
- Using welcoming and inclusive language
- Being respectful of differing viewpoints
- Gracefully accepting constructive criticism
- Focusing on what is best for the community

**Unacceptable behavior:**
- Trolling, insulting, or derogatory comments
- Public or private harassment
- Publishing others' private information
- Other conduct which could be considered inappropriate

### Enforcement

Violations may result in:
1. Warning
2. Temporary ban
3. Permanent ban

Report violations to: conduct@example.com

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to make this project better! 🎉
