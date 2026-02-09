# Feature Specification: Kubernetes Deployment with Helm

## Metadata
- **Feature ID:** kubernetes-deployment
- **Version:** 1.0.0
- **Status:** Implemented
- **Created:** 2026-02-09
- **Last Updated:** 2026-02-09
- **Owner:** DevOps Team

## Overview

Deploy the Todo Chat Bot application (full-stack with backend, frontend, and PostgreSQL database) to Kubernetes using Helm charts for local development with Minikube.

## Business Context

### Problem Statement
The application needs to be containerized and deployed in a Kubernetes environment to:
- Ensure consistency across development, staging, and production environments
- Enable easy scaling and management of services
- Provide infrastructure as code for reproducible deployments
- Support local development with Minikube

### Goals
1. Create production-ready Docker images for backend and frontend
2. Develop Helm charts for Kubernetes deployment
3. Configure services for local access via Minikube
4. Implement health checks and resource management
5. Enable easy deployment and teardown of the application stack

### Success Metrics
- Successful deployment of all three services (backend, frontend, database)
- All pods running and healthy within 2 minutes of deployment
- Frontend accessible via NodePort on port 30300
- Backend API accessible via NodePort on port 30800
- Database persistence working correctly
- Zero downtime during updates (rolling updates)

## Functional Requirements

### FR-1: Backend Containerization
**Priority:** High
**Description:** Create a Docker image for the FastAPI backend application

**Acceptance Criteria:**
- Dockerfile builds successfully
- Image size optimized (< 500MB)
- Application runs on port 7860
- Environment variables configurable
- Health check endpoint accessible at `/`
- Database connection configurable via DATABASE_URL

### FR-2: Frontend Containerization
**Priority:** High
**Description:** Create a Docker image for the Next.js frontend application

**Acceptance Criteria:**
- Dockerfile builds successfully using multi-stage build
- Image size optimized (< 300MB)
- Application runs on port 3000
- API URL configurable via environment variable
- Static assets served correctly
- Production build with standalone output

### FR-3: Helm Chart Structure
**Priority:** High
**Description:** Create Helm chart with proper structure and templates

**Acceptance Criteria:**
- Chart.yaml with proper metadata
- values.yaml with all configurable parameters
- Deployment templates for all three services
- Service templates for network access
- ConfigMap for frontend configuration
- PersistentVolumeClaim for database storage
- Helper templates for common labels

### FR-4: Backend Deployment
**Priority:** High
**Description:** Deploy FastAPI backend to Kubernetes

**Acceptance Criteria:**
- Deployment with 1 replica
- Container port 7860 exposed
- Environment variables for DATABASE_URL and SECRET_KEY
- Liveness probe checking health endpoint
- Readiness probe checking health endpoint
- Resource limits: 500m CPU, 512Mi memory
- Resource requests: 100m CPU, 256Mi memory
- ImagePullPolicy set to Never for local images

### FR-5: Frontend Deployment
**Priority:** High
**Description:** Deploy Next.js frontend to Kubernetes

**Acceptance Criteria:**
- Deployment with 1 replica
- Container port 3000 exposed
- Environment variable for NEXT_PUBLIC_API_URL
- Liveness probe checking root endpoint
- Readiness probe checking root endpoint
- Resource limits: 300m CPU, 256Mi memory
- Resource requests: 50m CPU, 128Mi memory
- ImagePullPolicy set to Never for local images

### FR-6: PostgreSQL Deployment
**Priority:** High
**Description:** Deploy PostgreSQL database to Kubernetes

**Acceptance Criteria:**
- Deployment with 1 replica
- Container port 5432 exposed
- Environment variables for database credentials
- Persistent volume for data storage (1Gi)
- Liveness probe using pg_isready
- Readiness probe using pg_isready
- Resource limits: 500m CPU, 512Mi memory
- Resource requests: 100m CPU, 256Mi memory
- Data persists across pod restarts

### FR-7: Service Configuration
**Priority:** High
**Description:** Configure Kubernetes services for network access

**Acceptance Criteria:**
- Backend service: NodePort type, port 7860, nodePort 30800
- Frontend service: NodePort type, port 3000, nodePort 30300
- PostgreSQL service: ClusterIP type, port 5432 (internal only)
- Services properly route traffic to pods
- Service discovery working between services

### FR-8: Configuration Management
**Priority:** Medium
**Description:** Use ConfigMaps for application configuration

**Acceptance Criteria:**
- Frontend ConfigMap with API URL
- ConfigMap values injected as environment variables
- Configuration changes trigger pod updates
- No secrets stored in ConfigMaps

### FR-9: Documentation
**Priority:** High
**Description:** Provide comprehensive deployment documentation

**Acceptance Criteria:**
- README with step-by-step deployment instructions
- Troubleshooting guide
- Architecture diagram
- NOTES.txt template with post-install instructions
- Commands for accessing services
- Uninstall instructions

## Non-Functional Requirements

### NFR-1: Performance
- Pod startup time < 30 seconds
- Health check response time < 1 second
- Image pull time < 2 minutes (first time)
- Helm install time < 3 minutes

### NFR-2: Reliability
- Health checks configured for all services
- Automatic pod restart on failure
- Database data persists across pod restarts
- Rolling updates with zero downtime

### NFR-3: Security
- No secrets in values.yaml (use placeholders)
- Database credentials configurable
- Services use least privilege
- Network policies can be added later
- Container runs as non-root user (frontend)

### NFR-4: Maintainability
- Helm chart follows best practices
- Values.yaml well-documented
- Template files use helpers for consistency
- Resource limits prevent resource exhaustion
- Logs accessible via kubectl logs

### NFR-5: Scalability
- Backend can scale horizontally (future)
- Frontend can scale horizontally (future)
- Database uses persistent storage
- Resource requests/limits defined

## Technical Constraints

1. **Local Development:** Minikube environment only (not production-ready)
2. **Image Registry:** Images built locally, not pushed to registry
3. **Database:** Single PostgreSQL instance (no replication)
4. **Storage:** Local persistent volume (not distributed storage)
5. **Networking:** NodePort services (not LoadBalancer or Ingress)
6. **Secrets Management:** Plain text in values.yaml (not Kubernetes Secrets)

## Dependencies

### External Dependencies
- Minikube installed and running
- Docker installed
- Helm 3 installed
- kubectl configured

### Internal Dependencies
- Backend application code
- Frontend application code
- Database schema and migrations

## Out of Scope

The following are explicitly out of scope for this feature:
- Production deployment configuration
- CI/CD pipeline integration
- Monitoring and alerting setup
- Log aggregation
- Ingress controller configuration
- TLS/SSL certificates
- Database backup and restore
- Multi-environment configuration (dev/staging/prod)
- Horizontal Pod Autoscaling
- Network policies
- Service mesh integration
- Container image scanning
- Kubernetes Secrets management

## User Stories

### US-1: Developer Deploys Application Locally
**As a** developer
**I want to** deploy the entire application stack to Minikube with a single command
**So that** I can test the application in a Kubernetes environment

**Acceptance Criteria:**
- Run `helm install todo-app .` to deploy
- All pods become ready within 2 minutes
- Can access frontend at http://<minikube-ip>:30300
- Can access backend at http://<minikube-ip>:30800

### US-2: Developer Updates Application
**As a** developer
**I want to** update the application after making code changes
**So that** I can test my changes in Kubernetes

**Acceptance Criteria:**
- Rebuild Docker images
- Run `helm upgrade todo-app .` to update
- Rolling update with zero downtime
- New pods use updated images

### US-3: Developer Troubleshoots Issues
**As a** developer
**I want to** access logs and pod information
**So that** I can debug issues

**Acceptance Criteria:**
- Can view logs with `kubectl logs`
- Can describe pods with `kubectl describe`
- Can exec into pods with `kubectl exec`
- Health check status visible

### US-4: Developer Tears Down Environment
**As a** developer
**I want to** remove the entire application stack
**So that** I can clean up resources

**Acceptance Criteria:**
- Run `helm uninstall todo-app` to remove
- All resources deleted
- Persistent volume can be optionally retained

## API Contracts

### Backend API
- **Base URL:** http://backend-service:7860/api
- **Health Check:** GET /
- **Authentication:** JWT Bearer tokens
- **Endpoints:**
  - POST /api/auth/register
  - POST /api/auth/login
  - GET /api/auth/me
  - GET /api/tasks
  - POST /api/tasks
  - PUT /api/tasks/{id}
  - DELETE /api/tasks/{id}
  - PATCH /api/tasks/{id}/complete

### Frontend
- **Port:** 3000
- **Environment Variable:** NEXT_PUBLIC_API_URL
- **Health Check:** GET /

### Database
- **Host:** postgres-service
- **Port:** 5432
- **Database:** todo_app
- **Connection String:** postgresql://user:password@postgres-service:5432/todo_app

## Testing Strategy

### Unit Tests
- Helm chart linting with `helm lint`
- Template rendering validation
- Values schema validation

### Integration Tests
- Deploy to Minikube
- Verify all pods running
- Test service connectivity
- Verify health checks passing

### End-to-End Tests
- Deploy application
- Register new user via frontend
- Create todo items
- Verify data persists after pod restart
- Upgrade deployment
- Verify zero downtime

## Rollout Plan

### Phase 1: Setup (Completed)
- Create Dockerfile for backend
- Create Dockerfile for frontend
- Build images locally

### Phase 2: Helm Chart Development (Completed)
- Create Chart.yaml and values.yaml
- Create deployment templates
- Create service templates
- Create ConfigMap and PVC

### Phase 3: Testing (Completed)
- Deploy to Minikube
- Verify all services running
- Test connectivity
- Validate health checks

### Phase 4: Documentation (Completed)
- Write README
- Create troubleshooting guide
- Add NOTES.txt template

## Risk Assessment

### High Risks
1. **Database data loss:** Mitigated by persistent volumes
2. **Image build failures:** Mitigated by proper Dockerfile testing
3. **Port conflicts:** Mitigated by using non-standard NodePorts

### Medium Risks
1. **Resource exhaustion:** Mitigated by resource limits
2. **Health check failures:** Mitigated by proper probe configuration
3. **Network connectivity issues:** Mitigated by service discovery

### Low Risks
1. **Helm chart syntax errors:** Mitigated by helm lint
2. **Configuration errors:** Mitigated by documentation

## Future Enhancements

1. Add Ingress controller for better routing
2. Implement Kubernetes Secrets for sensitive data
3. Add Horizontal Pod Autoscaler
4. Implement network policies
5. Add monitoring with Prometheus/Grafana
6. Implement log aggregation with ELK stack
7. Add CI/CD pipeline integration
8. Create production-ready configuration
9. Implement database backup/restore
10. Add service mesh (Istio/Linkerd)

## References

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Helm Documentation](https://helm.sh/docs/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Next.js Deployment](https://nextjs.org/docs/deployment)
- [FastAPI Deployment](https://fastapi.tiangolo.com/deployment/)
