# Project Constitution

## Project Overview
**Project Name:** Todo Chat Bot - Kubernetes Deployment
**Version:** 1.0.0
**Last Updated:** 2026-02-09

This project implements a full-stack Todo application with authentication, deployed on Kubernetes using Helm charts for local development with Minikube.

## Core Principles

### 1. Code Quality
- Write clean, readable, and maintainable code
- Follow language-specific best practices (Python PEP 8, TypeScript/JavaScript ESLint)
- Use meaningful variable and function names
- Keep functions small and focused (single responsibility)
- Avoid code duplication (DRY principle)
- Comment complex logic, not obvious code

### 2. Testing Standards
- Write tests for all critical functionality
- Maintain minimum 80% code coverage for backend
- Test edge cases and error conditions
- Use integration tests for API endpoints
- Perform end-to-end testing for critical user flows
- Test Kubernetes deployments in local environment before production

### 3. Security Requirements
- Never commit secrets, API keys, or credentials to version control
- Use environment variables for configuration
- Implement proper authentication and authorization
- Validate and sanitize all user inputs
- Use HTTPS in production
- Follow OWASP Top 10 security guidelines
- Use secure password hashing (bcrypt/argon2)
- Implement rate limiting on API endpoints
- Use Kubernetes secrets for sensitive data

### 4. Architecture Principles
- Follow microservices architecture patterns
- Separate concerns (frontend, backend, database)
- Use containerization for consistency across environments
- Implement health checks and readiness probes
- Design for scalability and resilience
- Use declarative configuration (Infrastructure as Code)
- Follow 12-factor app methodology
- Implement proper logging and monitoring

### 5. Development Workflow
- Use Git for version control
- Create feature branches for new work
- Write descriptive commit messages
- Review code before merging
- Keep main branch deployable at all times
- Use semantic versioning
- Document architectural decisions (ADRs)
- Maintain up-to-date README and documentation

### 6. Kubernetes Standards
- Use Helm charts for deployment management
- Define resource limits and requests
- Implement liveness and readiness probes
- Use ConfigMaps for configuration
- Use Secrets for sensitive data
- Label resources consistently
- Use namespaces for environment separation
- Implement proper RBAC policies

### 7. API Design
- Follow RESTful principles
- Use proper HTTP methods and status codes
- Version APIs appropriately
- Document APIs (OpenAPI/Swagger)
- Implement proper error handling
- Use consistent response formats
- Implement pagination for list endpoints
- Use proper authentication mechanisms (JWT)

### 8. Frontend Standards
- Use TypeScript for type safety
- Follow React best practices
- Implement responsive design
- Optimize for performance (lazy loading, code splitting)
- Handle errors gracefully
- Provide user feedback for actions
- Implement proper form validation
- Use environment variables for API endpoints

### 9. Database Standards
- Use migrations for schema changes
- Index frequently queried columns
- Implement proper foreign key constraints
- Use transactions for multi-step operations
- Backup data regularly
- Use connection pooling
- Implement proper error handling
- Document schema design

### 10. Documentation Requirements
- Maintain up-to-date README
- Document setup and deployment procedures
- Create architecture diagrams
- Document API endpoints
- Write inline code comments for complex logic
- Maintain changelog
- Document troubleshooting steps
- Create runbooks for operations

## Technology Stack

### Backend
- **Language:** Python 3.10+
- **Framework:** FastAPI
- **ORM:** SQLModel
- **Database:** PostgreSQL 15
- **Authentication:** JWT tokens with bcrypt

### Frontend
- **Language:** TypeScript
- **Framework:** Next.js 14
- **UI Library:** React 18
- **Styling:** Tailwind CSS
- **State Management:** React Context/Hooks

### Infrastructure
- **Container Runtime:** Docker
- **Orchestration:** Kubernetes (Minikube for local)
- **Package Manager:** Helm 3
- **Database:** PostgreSQL 15 (containerized)

## Non-Negotiables

1. **No secrets in code** - All sensitive data must use environment variables or Kubernetes secrets
2. **All changes must be tested** - No untested code in main branch
3. **Security first** - Security considerations must be addressed before deployment
4. **Documentation required** - All features must be documented
5. **Code review mandatory** - No direct commits to main branch
6. **Resource limits required** - All Kubernetes deployments must define resource limits
7. **Health checks required** - All services must implement health check endpoints

## Success Criteria

A feature is considered complete when:
- [ ] All acceptance criteria are met
- [ ] Tests are written and passing
- [ ] Code is reviewed and approved
- [ ] Documentation is updated
- [ ] Security review is completed
- [ ] Deployment is successful in local environment
- [ ] Health checks are passing
- [ ] No critical bugs or security issues

## Maintenance and Evolution

This constitution is a living document and should be:
- Reviewed quarterly
- Updated when new patterns emerge
- Refined based on team feedback
- Versioned with the project
- Communicated to all team members
