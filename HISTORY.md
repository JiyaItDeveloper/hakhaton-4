# History - Phase 4 Todo Application

## Session: February 8, 2026

1. Fixed Docker build - Changed Python 3.13 to 3.11
2. Fixed import errors - Changed relative to absolute imports
3. Fixed JWT library - Used python-jose instead of PyJWT
4. Added database connection retry logic
5. Fixed frontend API URL - Changed to local backend
6. Fixed bcrypt password length - Truncated to 72 bytes
7. Added Docker health checks for database
8. Created Helm charts for Kubernetes deployment
9. Created CONSTITUTION.md and SPECS.md
10. Consolidated to single todo-chat-bot Helm chart

## Final Structure
- Backend: FastAPI + PostgreSQL
- Frontend: Next.js + React
- Deployment: Docker Compose + Kubernetes (Helm)
- Ports: Frontend 3000/30300, Backend 8000/30800

---

## Complete Minikube Deployment Commands

### 1. Start Minikube
```bash
minikube start --cpus=4 --memory=8192
```

### 2. Configure Docker to use Minikube
```bash
minikube docker-env | Invoke-Expression
```

### 3. Build Docker Images
```bash
# Backend
cd "c:\Users\UNI-TECH\Desktop\hackhaton-2 phase4\backend"
docker build -t hackhaton-2phase4-backend:latest .

# Frontend
cd "c:\Users\UNI-TECH\Desktop\hackhaton-2 phase4\frontend"
docker build -t hackhaton-2phase4-frontend:latest .
```

### 4. Verify Images
```bash
docker images | findstr hackhaton
```

### 5. Deploy with Helm
```bash
cd "c:\Users\UNI-TECH\Desktop\hackhaton-2 phase4\todo-chat-bot"
helm install todo-app .
```

### 6. Check Deployment Status
```bash
# Check pods
kubectl get pods

# Check services
kubectl get services

# Check deployments
kubectl get deployments

# Check PVC
kubectl get pvc
```

### 7. Watch Pods Starting
```bash
kubectl get pods -w
```

### 8. Get Minikube IP
```bash
minikube ip
```

### 9. Access Application
```
Frontend: http://<minikube-ip>:30300
Backend: http://<minikube-ip>:30800
```

### 10. View Logs (if needed)
```bash
# Backend logs
kubectl logs deployment/backend

# Frontend logs
kubectl logs deployment/frontend

# Database logs
kubectl logs deployment/postgres
```

### 11. Troubleshooting Commands
```bash
# Describe pod
kubectl describe pod <pod-name>

# Get events
kubectl get events --sort-by='.lastTimestamp'

# Restart deployment
kubectl rollout restart deployment/backend
```

### 12. Update Deployment
```bash
# Rebuild images
minikube docker-env | Invoke-Expression
docker build -t hackhaton-2phase4-backend:latest ./backend
docker build -t hackhaton-2phase4-frontend:latest ./frontend

# Upgrade Helm release
helm upgrade todo-app ./todo-chat-bot
```

### 13. Uninstall
```bash
# Remove Helm release
helm uninstall todo-app

# Delete PVC (optional)
kubectl delete pvc postgres-pvc
```

### 14. Stop Minikube
```bash
minikube stop
```

### 15. Delete Minikube (complete cleanup)
```bash
minikube delete
```
