# Implementation Plan: Kubernetes Deployment with Helm

## Metadata
- **Feature ID:** kubernetes-deployment
- **Version:** 1.0.0
- **Status:** Implemented
- **Created:** 2026-02-09
- **Last Updated:** 2026-02-09
- **Related Spec:** specs/kubernetes-deployment/spec.md

## Executive Summary

This plan outlines the implementation approach for deploying the Todo Chat Bot application to Kubernetes using Helm charts. The deployment includes three main components: FastAPI backend, Next.js frontend, and PostgreSQL database, all orchestrated through Helm for local development with Minikube.

## Scope and Dependencies

### In Scope
- Docker image creation for backend and frontend
- Helm chart structure and templates
- Kubernetes deployment manifests
- Service configuration for network access
- Persistent storage for database
- Health checks and resource management
- Local deployment documentation

### Out of Scope
- Production deployment configuration
- CI/CD pipeline integration
- Monitoring and alerting
- Ingress controller setup
- TLS/SSL configuration
- Multi-environment management
- Kubernetes Secrets (using plain values for local dev)

### External Dependencies
- Minikube (local Kubernetes cluster)
- Docker (container runtime)
- Helm 3 (package manager)
- kubectl (Kubernetes CLI)

### Internal Dependencies
- Backend application (FastAPI with SQLModel)
- Frontend application (Next.js with TypeScript)
- Database schema and migrations

## Key Architectural Decisions

### Decision 1: Container Image Strategy
**Options Considered:**
1. Build images and push to Docker Hub
2. Build images locally in Minikube's Docker daemon
3. Use external registry (GCR, ECR)

**Decision:** Build images locally in Minikube's Docker daemon

**Rationale:**
- Faster iteration for local development
- No need for registry credentials
- Reduced network overhead
- Simpler setup for developers
- ImagePullPolicy: Never ensures local images are used

**Trade-offs:**
- Images not available outside Minikube
- Must rebuild images after Minikube restart
- Not suitable for production

### Decision 2: Service Exposure Strategy
**Options Considered:**
1. NodePort services
2. LoadBalancer services
3. Ingress controller
4. Port forwarding only

**Decision:** NodePort services for frontend and backend

**Rationale:**
- Simple access via Minikube IP
- No additional components required
- Suitable for local development
- Easy to understand and debug
- Direct access without DNS configuration

**Trade-offs:**
- Port range limited (30000-32767)
- Not production-ready
- No path-based routing
- No TLS termination

### Decision 3: Database Persistence Strategy
**Options Considered:**
1. EmptyDir volume (ephemeral)
2. HostPath volume
3. PersistentVolumeClaim with dynamic provisioning
4. StatefulSet with volumeClaimTemplates

**Decision:** PersistentVolumeClaim with dynamic provisioning

**Rationale:**
- Data persists across pod restarts
- Minikube supports dynamic provisioning
- Standard Kubernetes approach
- Easy to understand and manage
- Suitable for single-instance database

**Trade-offs:**
- Data tied to Minikube cluster
- No replication or backup
- Single point of failure
- Not suitable for production

### Decision 4: Configuration Management
**Options Considered:**
1. Environment variables in deployment
2. ConfigMaps
3. Kubernetes Secrets
4. External configuration service

**Decision:** ConfigMaps for non-sensitive data, environment variables for sensitive data

**Rationale:**
- ConfigMaps for frontend API URL (non-sensitive)
- Environment variables in values.yaml for database credentials (local dev)
- Clear separation of concerns
- Easy to update configuration
- Standard Kubernetes pattern

**Trade-offs:**
- Secrets in plain text in values.yaml (acceptable for local dev)
- Not production-ready security
- Manual secret rotation

### Decision 5: Health Check Strategy
**Options Considered:**
1. No health checks
2. Liveness probes only
3. Readiness probes only
4. Both liveness and readiness probes

**Decision:** Both liveness and readiness probes for all services

**Rationale:**
- Liveness probes restart unhealthy pods
- Readiness probes prevent traffic to unready pods
- Better reliability and availability
- Standard Kubernetes best practice
- Helps with debugging

**Trade-offs:**
- Slightly more complex configuration
- Need to implement health check endpoints
- Potential for probe-induced restarts

### Decision 6: Resource Management
**Options Considered:**
1. No resource limits
2. Limits only
3. Requests only
4. Both requests and limits

**Decision:** Both requests and limits for all containers

**Rationale:**
- Prevents resource exhaustion
- Ensures fair resource allocation
- Helps Kubernetes scheduler
- Protects against memory leaks
- Standard best practice

**Trade-offs:**
- Need to tune values based on actual usage
- May need adjustment over time
- Can limit performance if set too low

### Decision 7: Frontend Build Strategy
**Options Considered:**
1. Development build in container
2. Production build with standalone output
3. Static export
4. Server-side rendering with custom server

**Decision:** Production build with standalone output

**Rationale:**
- Optimized bundle size
- Better performance
- Self-contained deployment
- Includes only necessary dependencies
- Recommended by Next.js for Docker

**Trade-offs:**
- Longer build time
- Requires proper next.config.js configuration
- More complex Dockerfile

## Interfaces and API Contracts

### Backend Service
**Service Name:** backend-service
**Type:** NodePort
**Internal Port:** 7860
**External NodePort:** 30800
**Endpoints:**
- Health: GET /
- API Base: /api

**Environment Variables:**
- DATABASE_URL: postgresql://user:password@postgres-service:5432/todo_app
- SECRET_KEY: JWT signing key
- ENVIRONMENT: development

### Frontend Service
**Service Name:** frontend-service
**Type:** NodePort
**Internal Port:** 3000
**External NodePort:** 30300
**Endpoints:**
- Health: GET /

**Environment Variables:**
- NEXT_PUBLIC_API_URL: http://backend-service:7860/api

### PostgreSQL Service
**Service Name:** postgres-service
**Type:** ClusterIP (internal only)
**Port:** 5432
**Endpoints:**
- PostgreSQL protocol on port 5432

**Environment Variables:**
- POSTGRES_DB: todo_app
- POSTGRES_USER: user
- POSTGRES_PASSWORD: password
- PGDATA: /var/lib/postgresql/data/pgdata

## Non-Functional Requirements

### Performance
- **Pod Startup Time:** < 30 seconds
  - Backend: ~15 seconds (Python app initialization)
  - Frontend: ~10 seconds (Node.js startup)
  - PostgreSQL: ~20 seconds (database initialization)

- **Health Check Response:** < 1 second
  - HTTP probes with 5-second timeout
  - Initial delay: 5-30 seconds depending on service

- **Resource Usage:**
  - Backend: 100m-500m CPU, 256Mi-512Mi memory
  - Frontend: 50m-300m CPU, 128Mi-256Mi memory
  - PostgreSQL: 100m-500m CPU, 256Mi-512Mi memory

### Reliability
- **Availability:** 99% uptime for local development
- **Recovery Time:** < 1 minute for pod restart
- **Data Durability:** Persistent volume survives pod restarts
- **Health Checks:**
  - Liveness: 10-second interval, 3 failures = restart
  - Readiness: 5-second interval, 3 failures = remove from service

### Security
- **Authentication:** JWT tokens for API access
- **Database Credentials:** Configurable via values.yaml
- **Network Isolation:** PostgreSQL not exposed externally
- **Container Security:** Frontend runs as non-root user
- **Secrets Management:** Plain text acceptable for local dev only

### Maintainability
- **Helm Chart Structure:** Standard chart layout
- **Template Helpers:** Reusable label and name functions
- **Documentation:** Comprehensive README and NOTES.txt
- **Logging:** stdout/stderr captured by Kubernetes
- **Debugging:** kubectl exec and logs available

## Data Management and Migration

### Database Schema
- **Source of Truth:** Backend models (SQLModel)
- **Migration Strategy:** Automatic table creation on startup
- **Schema Evolution:** Manual migrations for production
- **Data Retention:** Persistent until PVC deleted

### Persistent Storage
- **Storage Class:** Default (Minikube provisioner)
- **Access Mode:** ReadWriteOnce
- **Size:** 1Gi
- **Backup:** Manual (kubectl cp or pg_dump)
- **Restore:** Manual (kubectl cp or psql)

## Operational Readiness

### Observability
**Logs:**
- Application logs to stdout/stderr
- Accessible via `kubectl logs`
- No log aggregation for local dev

**Metrics:**
- Kubernetes resource metrics
- Accessible via `kubectl top`
- No custom metrics for local dev

**Traces:**
- Not implemented for local dev

### Deployment Strategy
**Initial Deployment:**
1. Build Docker images
2. Install Helm chart
3. Wait for pods to be ready
4. Verify health checks

**Updates:**
1. Rebuild Docker images
2. Upgrade Helm release
3. Rolling update (one pod at a time)
4. Verify new pods healthy

**Rollback:**
1. `helm rollback todo-app`
2. Previous revision restored
3. Pods restarted with old images

### Runbooks

#### Deploy Application
```bash
# Set Docker environment
eval $(minikube docker-env)

# Build images
cd backend && docker build -t hackhaton2-phase2-backend:latest .
cd frontend && docker build -t hackhaton2-phase2-frontend:latest .

# Install Helm chart
cd todo-chat-bot
helm install todo-app .

# Verify deployment
kubectl get pods
kubectl get services
```

#### Update Application
```bash
# Rebuild images
eval $(minikube docker-env)
docker build -t hackhaton2-phase2-backend:latest backend/
docker build -t hackhaton2-phase2-frontend:latest frontend/

# Upgrade release
helm upgrade todo-app todo-chat-bot/

# Verify update
kubectl rollout status deployment/backend
kubectl rollout status deployment/frontend
```

#### Troubleshoot Issues
```bash
# Check pod status
kubectl get pods
kubectl describe pod <pod-name>

# Check logs
kubectl logs -f deployment/backend
kubectl logs -f deployment/frontend
kubectl logs -f deployment/postgres

# Check services
kubectl get services
kubectl describe service backend-service

# Check persistent volume
kubectl get pvc
kubectl describe pvc postgres-pvc
```

#### Clean Up
```bash
# Uninstall release
helm uninstall todo-app

# Verify cleanup
kubectl get all
kubectl get pvc

# Optional: Delete PVC
kubectl delete pvc postgres-pvc
```

## Risk Analysis and Mitigation

### High Risks

**Risk 1: Database Data Loss**
- **Impact:** Loss of all user data and todos
- **Probability:** Medium (pod deletion, PVC deletion)
- **Mitigation:**
  - Use PersistentVolumeClaim
  - Document backup procedures
  - Warn users before deleting PVC
- **Contingency:** Manual database backup before major changes

**Risk 2: Image Build Failures**
- **Impact:** Cannot deploy or update application
- **Probability:** Medium (dependency issues, syntax errors)
- **Mitigation:**
  - Test Dockerfiles locally
  - Use multi-stage builds
  - Pin dependency versions
- **Contingency:** Keep working images tagged

**Risk 3: Port Conflicts**
- **Impact:** Cannot access services
- **Probability:** Low (NodePort range is large)
- **Mitigation:**
  - Use non-standard ports (30300, 30800)
  - Document port usage
  - Make ports configurable in values.yaml
- **Contingency:** Change NodePort values

### Medium Risks

**Risk 4: Resource Exhaustion**
- **Impact:** Pods killed by OOM, slow performance
- **Probability:** Medium (memory leaks, high load)
- **Mitigation:**
  - Set resource limits
  - Monitor resource usage
  - Tune limits based on actual usage
- **Contingency:** Increase resource limits

**Risk 5: Health Check Failures**
- **Impact:** Pods constantly restarting
- **Probability:** Medium (slow startup, probe misconfiguration)
- **Mitigation:**
  - Set appropriate initial delays
  - Test health check endpoints
  - Use reasonable timeout values
- **Contingency:** Adjust probe configuration

**Risk 6: Network Connectivity Issues**
- **Impact:** Services cannot communicate
- **Probability:** Low (Kubernetes DNS issues)
- **Mitigation:**
  - Use service names for discovery
  - Test connectivity between pods
  - Document service endpoints
- **Contingency:** Use IP addresses temporarily

### Low Risks

**Risk 7: Helm Chart Syntax Errors**
- **Impact:** Deployment fails
- **Probability:** Low (caught by helm lint)
- **Mitigation:**
  - Run helm lint before install
  - Test template rendering
  - Use helm template to preview
- **Contingency:** Fix syntax and retry

**Risk 8: Configuration Errors**
- **Impact:** Application misconfigured
- **Probability:** Low (well-documented)
- **Mitigation:**
  - Document all configuration options
  - Use sensible defaults
  - Validate values where possible
- **Contingency:** Update values.yaml and upgrade

## Evaluation and Validation

### Definition of Done
- [x] Backend Dockerfile created and tested
- [x] Frontend Dockerfile created and tested
- [x] Helm chart structure created
- [x] All deployment templates created
- [x] All service templates created
- [x] ConfigMap and PVC templates created
- [x] Health checks configured
- [x] Resource limits defined
- [x] Documentation completed
- [x] Successfully deployed to Minikube
- [x] All pods running and healthy
- [x] Services accessible via NodePort
- [x] Database persistence verified

### Testing Checklist
- [x] Helm chart lints without errors
- [x] Templates render correctly
- [x] Images build successfully
- [x] Pods start within 30 seconds
- [x] Health checks pass
- [x] Frontend accessible at NodePort 30300
- [x] Backend accessible at NodePort 30800
- [x] Database connection works
- [x] Data persists after pod restart
- [x] Rolling update works
- [x] Rollback works
- [x] Uninstall cleans up resources

### Acceptance Criteria
All functional requirements from spec.md must be met:
- FR-1: Backend containerization ✓
- FR-2: Frontend containerization ✓
- FR-3: Helm chart structure ✓
- FR-4: Backend deployment ✓
- FR-5: Frontend deployment ✓
- FR-6: PostgreSQL deployment ✓
- FR-7: Service configuration ✓
- FR-8: Configuration management ✓
- FR-9: Documentation ✓

## Implementation Timeline

### Phase 1: Docker Images (Completed)
- Backend Dockerfile created
- Frontend Dockerfile created
- .dockerignore files created
- next.config.js updated for standalone output
- Images built and tested locally

### Phase 2: Helm Chart Structure (Completed)
- Chart.yaml created
- values.yaml created with all parameters
- _helpers.tpl created for common templates
- Directory structure established

### Phase 3: Kubernetes Manifests (Completed)
- Backend deployment and service
- Frontend deployment and service
- PostgreSQL deployment, service, and PVC
- Frontend ConfigMap
- Health checks and resource limits added

### Phase 4: Documentation (Completed)
- README.md with deployment instructions
- NOTES.txt with post-install guidance
- Troubleshooting guide included
- Architecture documented

### Phase 5: Testing and Validation (Completed)
- Deployed to Minikube
- All services verified working
- Health checks validated
- Persistence tested
- Documentation verified

## Future Enhancements

### Short Term (Next Sprint)
1. Add Kubernetes Secrets for sensitive data
2. Implement proper secret rotation
3. Add resource quotas and limit ranges
4. Create namespace for isolation

### Medium Term (Next Quarter)
1. Add Ingress controller for better routing
2. Implement Horizontal Pod Autoscaler
3. Add network policies for security
4. Implement monitoring with Prometheus
5. Add log aggregation with ELK

### Long Term (Next Year)
1. Production-ready configuration
2. Multi-environment support (dev/staging/prod)
3. CI/CD pipeline integration
4. Database replication and backup
5. Service mesh integration (Istio/Linkerd)
6. GitOps with ArgoCD or Flux

## References and Resources

- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)
- [Helm Chart Best Practices](https://helm.sh/docs/chart_best_practices/)
- [Docker Multi-Stage Builds](https://docs.docker.com/develop/develop-images/multistage-build/)
- [Next.js Docker Deployment](https://nextjs.org/docs/deployment#docker-image)
- [FastAPI Deployment](https://fastapi.tiangolo.com/deployment/docker/)
- [PostgreSQL on Kubernetes](https://kubernetes.io/docs/tutorials/stateful-application/basic-stateful-set/)
