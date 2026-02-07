# Security Best Practices Implementation Guide

## 🔒 Security Features Implemented

This document outlines all security best practices implemented in this project according to DevSecOps principles.

---

## 1. Container Security

### ✅ Minimal Base Images
- **Flask Application**: Using `python:3.11.8-alpine3.19`
  - Alpine Linux provides minimal attack surface
  - Reduces image size from ~900MB to ~50MB
  - Fewer packages = fewer vulnerabilities

### ✅ Multi-Stage Builds
- **Builder Stage**: Compiles dependencies with build tools
- **Runtime Stage**: Only includes runtime dependencies
- **Benefit**: 60-70% reduction in final image size
- **Security**: Build tools not present in production image

### ✅ Version Pinning
```dockerfile
# Exact version pinning prevents unexpected updates
FROM python:3.11.8-alpine3.19
RUN apk add --no-cache gcc=13.2.1_git20231014-r0
```

### ✅ Non-Root User Execution
```dockerfile
# Create non-root user
RUN adduser -u 1001 -S appuser -G appgroup

# Switch to non-root
USER appuser
```
- Flask app runs as UID 1001
- MySQL uses built-in mysql user
- Prevents privilege escalation attacks

### ✅ Read-Only Filesystem (where applicable)
- Application code mounted as read-only
- Only /tmp and /var/tmp writable if needed
- Prevents runtime code injection

### ✅ Dropped Linux Capabilities
```yaml
cap_drop:
  - ALL
cap_add:
  - NET_BIND_SERVICE  # Only add required capabilities
```

### ✅ Security Options
```yaml
security_opt:
  - no-new-privileges:true  # Prevents privilege escalation
```

---

## 2. Docker Compose Security

### ✅ Environment Variables from .env File
```yaml
environment:
  - MYSQL_PASSWORD=${MYSQL_PASSWORD}  # No hardcoded secrets
```

### ✅ Internal Network Isolation
- Database NOT exposed externally
- Only Flask app exposed on port 5000
- Services communicate via internal Docker network

```yaml
db:
  expose:
    - "3306"  # Internal only, no ports: mapping
```

### ✅ Resource Limits
```yaml
deploy:
  resources:
    limits:
      cpus: '0.5'
      memory: 512M
```
- Prevents resource exhaustion attacks
- Ensures fair resource allocation

### ✅ Health Checks
```yaml
healthcheck:
  test: ["CMD", "python", "-c", "import urllib.request; ..."]
  interval: 30s
  timeout: 10s
  retries: 3
```
- Automatic container restart if unhealthy
- Dependency management (web waits for db)

---

## 3. Database Security

### ✅ Least Privilege User
```sql
GRANT SELECT, INSERT, UPDATE, DELETE ON appdb.* TO 'appuser'@'%';
-- NO GRANT ALL, NO SUPER privileges
```

### ✅ Separate Users
- **Root user**: Database administration only
- **App user**: Limited to CRUD operations on appdb
- **Principle**: Minimize blast radius of compromise

### ✅ Connection Security
- Database accessible only via Docker internal network
- No external exposure (port 3306 not published)
- Host-based authentication

---

## 4. Application Security

### ✅ No Debug Mode in Production
```python
debug_mode = os.getenv('FLASK_DEBUG', '0') == '1'
```

### ✅ Structured JSON Logging
```python
class JSONFormatter(logging.Formatter):
    def format(self, record):
        return json.dumps({
            'timestamp': datetime.utcnow().isoformat(),
            'level': record.levelname,
            'message': record.getMessage()
        })
```
- Facilitates log aggregation and analysis
- Easier SIEM integration

### ✅ Input Validation
```python
if not data or 'name' not in data or 'email' not in data:
    return jsonify({'error': 'Missing fields'}), 400
```

### ✅ Parameterized Queries
```python
cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))
```
- Prevents SQL injection attacks

---

## 5. Secrets Management

### ✅ .env File (Development)
```bash
# .env file (gitignored)
MYSQL_PASSWORD=SecurePassword123!
```

### ✅ .gitignore Protection
```gitignore
.env
*.env
!.env.example
*.pem
*.key
```

### ✅ Production Recommendations
For production deployments, use:
- **AWS Secrets Manager**
- **HashiCorp Vault**
- **Docker Secrets**
- **Azure Key Vault**

```yaml
# Example: Docker Secrets (Swarm mode)
secrets:
  db_password:
    external: true
```

---

## 6. Infrastructure Security (AWS)

### ✅ Security Groups (Principle of Least Privilege)
```hcl
# SSH - Admin IP only
ingress {
  from_port   = 22
  cidr_blocks = ["YOUR_IP/32"]  # Not 0.0.0.0/0
}

# Application - Specific IPs
ingress {
  from_port   = 5000
  cidr_blocks = ["YOUR_IP/32"]
}
```

### ✅ IAM Roles (No Hardcoded Credentials)
```hcl
resource "aws_iam_role" "ec2_role" {
  # Instance profile with minimal permissions
  # No AWS keys on EC2 instance
}
```

### ✅ IMDSv2 Required
```hcl
metadata_options {
  http_tokens = "required"  # IMDSv2 only
}
```

### ✅ Encrypted Storage
```hcl
root_block_device {
  encrypted = true
}
```

---

## 7. Image Scanning

### ✅ Trivy Integration
```bash
# Scan for vulnerabilities
trivy image --severity HIGH,CRITICAL flask_app:latest
```

### ✅ CI/CD Integration
```yaml
# .github/workflows/ci-cd.yml
- name: Run Trivy scanner
  uses: aquasecurity/trivy-action@master
  with:
    severity: 'CRITICAL,HIGH'
```

### ✅ SBOM Generation
```yaml
- name: Generate SBOM
  uses: anchore/sbom-action@v0
  with:
    format: spdx-json
```

---

## 8. Network Security

### ✅ Custom Bridge Network
```yaml
networks:
  app-network:
    driver: bridge
    ipam:
      config:
        - subnet: 172.20.0.0/16
```

### ✅ Network Segmentation
- Web tier: Public-facing (port 5000)
- Data tier: Internal only (not exposed)

---

## 9. Monitoring & Logging

### ✅ Centralized Logging
```yaml
logging:
  driver: "json-file"
  options:
    max-size: "10m"
    max-file: "3"
```

### ✅ Log Rotation
- Prevents disk space exhaustion
- Configurable retention policy

### ✅ Health Monitoring
- Container health checks
- Application health endpoints
- Database connectivity verification

---

## 10. Compliance & Auditing

### ✅ CIS Docker Benchmark Alignment
- Non-root containers ✓
- Read-only root filesystem (where possible) ✓
- Capabilities dropped ✓
- Resource limits set ✓
- Secrets not in images ✓

### ✅ Immutable Infrastructure
- Containers are ephemeral
- No SSH into containers
- Updates via image rebuild and redeploy

### ✅ Evidence Collection
```bash
./capture-evidence.sh  # Captures deployment evidence
```

---

## Security Checklist for Deployment

### Before Deployment
- [ ] Change all default passwords in .env
- [ ] Update IP whitelists in security groups
- [ ] Review and update resource limits
- [ ] Run security scan: `./security-scan.sh`
- [ ] Verify no secrets in git history

### During Deployment
- [ ] Verify containers run as non-root
- [ ] Check health check status
- [ ] Validate network isolation
- [ ] Review container logs for errors

### After Deployment
- [ ] Test all security controls
- [ ] Verify external access restrictions
- [ ] Run penetration tests (if applicable)
- [ ] Document deployment evidence
- [ ] Set up monitoring alerts

---

## Security Testing Commands

```bash
# 1. Verify non-root user
docker inspect flask_app --format='{{.Config.User}}'
# Expected: appuser or 1001

# 2. Check capabilities
docker inspect flask_app --format='{{.HostConfig.CapDrop}}'
# Expected: [ALL]

# 3. Port exposure check
docker ps --format "table {{.Names}}\t{{.Ports}}"
# MySQL should NOT have 0.0.0.0:3306

# 4. Scan for vulnerabilities
trivy image --severity HIGH,CRITICAL flask_app:latest

# 5. Check for secrets in image
docker history flask_app:latest | grep -i password
# Should return nothing

# 6. Network isolation test
docker exec flask_app nc -zv mysql_db 3306
# Should succeed (internal access)

# From host (external)
nc -zv localhost 3306
# Should fail (no external access to MySQL)
```

---

## Incident Response

### Container Compromise
1. Immediately stop affected container
2. Preserve logs: `docker logs <container> > incident.log`
3. Inspect container: `docker inspect <container> > inspect.json`
4. Rebuild from clean image
5. Review logs for IOCs

### Secret Exposure
1. Rotate all exposed credentials immediately
2. Review access logs
3. Update .env with new secrets
4. Redeploy with: `docker compose up -d --force-recreate`

---

## Continuous Improvement

### Regular Activities
- Weekly: Run vulnerability scans
- Monthly: Review and update dependencies
- Quarterly: Security audit and penetration testing
- Annually: Full security architecture review

### Metrics to Track
- Vulnerability count by severity
- Mean time to patch (MTTP)
- Security scan failures in CI/CD
- Number of security incidents

---

## References

- [CIS Docker Benchmark](https://www.cisecurity.org/benchmark/docker)
- [OWASP Docker Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)
- [Docker Security Best Practices](https://docs.docker.com/develop/security-best-practices/)
- [NIST Container Security Guide](https://www.nist.gov/publications/application-container-security-guide)

---

## Support

For security concerns or questions:
- Email: security@example.com
- Slack: #security-devsecops
- Wiki: https://wiki.example.com/security

**Remember**: Security is a continuous process, not a one-time implementation!
