# Todo Chat Bot - Full Stack Application

A modern, full-stack Todo application with user authentication, built with FastAPI, Next.js, and PostgreSQL, deployable to Kubernetes using Helm charts.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Development Setup](#development-setup)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Project Structure](#project-structure)
- [API Documentation](#api-documentation)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [Documentation](#documentation)
- [License](#license)

## 🎯 Overview

This project is a production-ready Todo application that demonstrates modern full-stack development practices with containerization and Kubernetes orchestration. It features user authentication, CRUD operations for todos, and a responsive web interface.

### Key Highlights

- 🔐 **Secure Authentication** - JWT-based authentication with bcrypt password hashing
- 📝 **Todo Management** - Complete CRUD operations for todo items
- 🎨 **Modern UI** - Responsive design with Tailwind CSS
- 🐳 **Containerized** - Docker images for all components
- ☸️ **Kubernetes Ready** - Helm charts for easy deployment
- 📊 **Database Persistence** - PostgreSQL with persistent storage
- 🏥 **Health Checks** - Liveness and readiness probes
- 📈 **Resource Management** - CPU and memory limits configured

## ✨ Features

### User Management
- User registration with email and password
- Secure login with JWT tokens
- User profile management
- Session management

### Todo Operations
- Create new todo items
- View all todos for logged-in user
- Update todo descriptions
- Mark todos as complete/incomplete
- Delete todos
- Filter and search todos

### Technical Features
- RESTful API design
- Token-based authentication
- CORS support for cross-origin requests
- Database migrations
- Health check endpoints
- Containerized deployment
- Kubernetes orchestration
- Persistent data storage

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         User Browser                         │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ HTTP (Port 30300)
                         │
┌────────────────────────▼────────────────────────────────────┐
│                    Frontend Service                          │
│                  (Next.js - Port 3000)                       │
│                                                              │
│  - React Components                                          │
│  - Tailwind CSS                                              │
│  - Client-side routing                                       │
│  - API client                                                │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ HTTP API (Port 30800)
                         │
┌────────────────────────▼────────────────────────────────────┐
│                    Backend Service                           │
│                  (FastAPI - Port 7860)                       │
│                                                              │
│  - REST API endpoints                                        │
│  - JWT authentication                                        │
│  - Business logic                                            │
│  - SQLModel ORM                                              │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ PostgreSQL Protocol (Port 5432)
                         │
┌────────────────────────▼────────────────────────────────────┐
│                   Database Service                           │
│                 (PostgreSQL 15)                              │
│                                                              │
│  - User data                                                 │
│  - Todo items                                                │
│  - Persistent storage (1Gi PVC)                              │
└──────────────────────────────────────────────────────────────┘
```

### Component Communication

- **Frontend → Backend**: HTTP REST API calls with JWT authentication
- **Backend → Database**: PostgreSQL protocol with connection pooling
- **Kubernetes Services**: Internal service discovery using DNS

## 🛠️ Technology Stack

### Backend
- **Language**: Python 3.10+
- **Framework**: FastAPI 0.104+
- **ORM**: SQLModel
- **Database**: PostgreSQL 15
- **Authentication**: JWT with bcrypt
- **Server**: Uvicorn (ASGI)

### Frontend
- **Language**: TypeScript
- **Framework**: Next.js 14
- **UI Library**: React 18
- **Styling**: Tailwind CSS 3.3
- **HTTP Client**: Fetch API
- **Build Tool**: Next.js built-in

### Infrastructure
- **Containerization**: Docker
- **Orchestration**: Kubernetes
- **Package Manager**: Helm 3
- **Local Development**: Minikube
- **Database**: PostgreSQL 15 (containerized)

### Development Tools
- **Version Control**: Git
- **Code Quality**: ESLint, Prettier
- **Type Checking**: TypeScript, Python type hints
- **Testing**: pytest (backend), Jest (frontend)

## 📦 Prerequisites

Before you begin, ensure you have the following installed:

### Required
- **Docker** (v20.10+) - [Install Docker](https://docs.docker.com/get-docker/)
- **Minikube** (v1.30+) - [Install Minikube](https://minikube.sigs.k8s.io/docs/start/)
- **Helm** (v3.12+) - [Install Helm](https://helm.sh/docs/intro/install/)
- **kubectl** (v1.27+) - [Install kubectl](https://kubernetes.io/docs/tasks/tools/)

### Optional
- **Node.js** (v18+) - For local frontend development
- **Python** (v3.10+) - For local backend development
- **PostgreSQL** (v15+) - For local database development

### System Requirements
- **OS**: Windows 10/11, macOS 10.15+, or Linux
- **RAM**: Minimum 8GB (16GB recommended)
- **Disk Space**: 20GB free space
- **CPU**: 2+ cores (4+ recommended)

## 🚀 Quick Start

Get the application running in 5 minutes:

```bash
# 1. Clone the repository
git clone <repository-url>
cd hackhaton-2-phase4

# 2. Start Minikube
minikube start --cpus=4 --memory=8192

# 3. Configure Docker to use Minikube
eval $(minikube docker-env)  # Linux/Mac
# OR
minikube docker-env | Invoke-Expression  # Windows PowerShell

# 4. Build Docker images
cd ../Hackaton2-phase2
docker build -t hackhaton2-phase2-backend:latest .
cd frontend
docker build -t hackhaton2-phase2-frontend:latest .

# 5. Deploy with Helm
cd ../../hackhaton-2-phase4/todo-chat-bot
helm install todo-app .

# 6. Wait for pods to be ready
kubectl get pods -w

# 7. Get access URL
minikube ip
# Access at: http://<minikube-ip>:30300
```

## 💻 Development Setup

### Backend Development

```bash
# Navigate to backend directory
cd Hackaton2-phase2/backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Linux/Mac
# OR
venv\Scripts\activate  # Windows

# Install dependencies
pip install -r ../requirements.txt

# Set environment variables
export DATABASE_URL="postgresql://user:password@localhost:5432/todo_app"
export SECRET_KEY="your-secret-key"

# Run development server
uvicorn main:app --reload --host 0.0.0.0 --port 7860
```

### Frontend Development

```bash
# Navigate to frontend directory
cd Hackaton2-phase2/frontend

# Install dependencies
npm install

# Set environment variables
echo "NEXT_PUBLIC_API_URL=http://localhost:7860/api" > .env.local

# Run development server
npm run dev

# Access at http://localhost:3000
```

### Database Setup (Local)

```bash
# Start PostgreSQL with Docker
docker run -d \
  --name postgres-dev \
  -e POSTGRES_DB=todo_app \
  -e POSTGRES_USER=user \
  -e POSTGRES_PASSWORD=password \
  -p 5432:5432 \
  postgres:15

# Verify connection
psql -h localhost -U user -d todo_app
```

## ☸️ Kubernetes Deployment

### Detailed Deployment Guide

#### Step 1: Prepare Minikube

```bash
# Start Minikube with adequate resources
minikube start --cpus=4 --memory=8192 --disk-size=20g

# Verify Minikube is running
minikube status

# Enable required addons
minikube addons enable storage-provisioner
minikube addons enable default-storageclass
```

#### Step 2: Build Docker Images

```bash
# Configure Docker environment
eval $(minikube docker-env)  # Linux/Mac
# OR
minikube docker-env | Invoke-Expression  # Windows PowerShell

# Build backend image
cd Hackaton2-phase2
docker build -t hackhaton2-phase2-backend:latest .

# Build frontend image
cd frontend
docker build -t hackhaton2-phase2-frontend:latest .

# Verify images
docker images | grep hackhaton2-phase2
```

#### Step 3: Deploy with Helm

```bash
# Navigate to Helm chart directory
cd ../../hackhaton-2-phase4/todo-chat-bot

# Validate chart
helm lint .

# Install the application
helm install todo-app .

# Watch deployment progress
kubectl get pods -w
```

#### Step 4: Verify Deployment

```bash
# Check all resources
kubectl get all

# Check pod status
kubectl get pods

# Check services
kubectl get services

# Check persistent volume claims
kubectl get pvc

# View logs
kubectl logs -f deployment/backend
kubectl logs -f deployment/frontend
kubectl logs -f deployment/postgres
```

#### Step 5: Access the Application

```bash
# Get Minikube IP
minikube ip

# Access URLs:
# Frontend: http://<minikube-ip>:30300
# Backend API: http://<minikube-ip>:30800/api
# Backend Health: http://<minikube-ip>:30800/

# Alternative: Port forwarding
kubectl port-forward svc/frontend-service 3000:3000
kubectl port-forward svc/backend-service 8000:7860
# Then access at:
# Frontend: http://localhost:3000
# Backend: http://localhost:8000/api
```

### Updating the Deployment

```bash
# Rebuild images (if code changed)
eval $(minikube docker-env)
docker build -t hackhaton2-phase2-backend:latest Hackaton2-phase2/
docker build -t hackhaton2-phase2-frontend:latest Hackaton2-phase2/frontend/

# Upgrade Helm release
helm upgrade todo-app todo-chat-bot/

# Watch rollout
kubectl rollout status deployment/backend
kubectl rollout status deployment/frontend
```

### Uninstalling

```bash
# Uninstall Helm release
helm uninstall todo-app

# Verify cleanup
kubectl get all

# Optional: Delete persistent volume claim
kubectl delete pvc postgres-pvc

# Stop Minikube
minikube stop

# Delete Minikube cluster (complete cleanup)
minikube delete
```

## 📁 Project Structure

```
hackhaton-2-phase4/
├── .specify/                      # SDD framework
│   ├── memory/
│   │   └── constitution.md        # Project principles
│   └── templates/                 # Document templates
│
├── specs/                         # Feature specifications
│   └── kubernetes-deployment/
│       ├── spec.md               # Requirements
│       ├── plan.md               # Implementation plan
│       └── tasks.md              # Detailed tasks
│
├── history/                       # Project history
│   └── prompts/
│       └── kubernetes-deployment/
│           └── 001-*.prompt.md   # PHR documentation
│
├── todo-chat-bot/                 # Helm chart
│   ├── Chart.yaml                # Chart metadata
│   ├── values.yaml               # Configuration values
│   ├── README.md                 # Deployment guide
│   └── templates/                # Kubernetes manifests
│       ├── _helpers.tpl          # Template helpers
│       ├── NOTES.txt             # Post-install notes
│       ├── backend-deployment.yaml
│       ├── backend-service.yaml
│       ├── frontend-deployment.yaml
│       ├── frontend-service.yaml
│       ├── frontend-configmap.yaml
│       ├── postgres-deployment.yaml
│       ├── postgres-service.yaml
│       └── postgres-pvc.yaml
│
└── README.md                      # This file

../Hackaton2-phase2/               # Application code
├── backend/                       # FastAPI backend
│   ├── main.py                   # Application entry
│   ├── models.py                 # Database models
│   ├── database.py               # Database config
│   ├── services/                 # Business logic
│   ├── schemas/                  # Pydantic schemas
│   └── utils/                    # Utilities
│
├── frontend/                      # Next.js frontend
│   ├── app/                      # App router pages
│   ├── components/               # React components
│   ├── lib/                      # Utilities
│   ├── public/                   # Static assets
│   ├── Dockerfile                # Frontend container
│   ├── .dockerignore             # Docker ignore
│   └── next.config.js            # Next.js config
│
├── Dockerfile                     # Backend container
└── requirements.txt               # Python dependencies
```

## 📚 API Documentation

### Authentication Endpoints

#### Register User
```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "name": "John Doe",
  "password": "securepassword"
}
```

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securepassword"
}

Response:
{
  "access_token": "eyJ...",
  "refresh_token": "eyJ...",
  "token_type": "bearer"
}
```

#### Get Current User
```http
GET /api/auth/me
Authorization: Bearer <access_token>
```

### Todo Endpoints

#### Get All Todos
```http
GET /api/tasks
Authorization: Bearer <access_token>
```

#### Create Todo
```http
POST /api/tasks
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "description": "Buy groceries",
  "completed": false
}
```

#### Update Todo
```http
PUT /api/tasks/{todo_id}
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "description": "Buy groceries and cook dinner",
  "completed": false
}
```

#### Toggle Completion
```http
PATCH /api/tasks/{todo_id}/complete
Authorization: Bearer <access_token>
```

#### Delete Todo
```http
DELETE /api/tasks/{todo_id}
Authorization: Bearer <access_token>
```

### Health Check
```http
GET /
Response: {"message": "Todo Web Application API", "status": "healthy"}
```

## 🧪 Testing

### Backend Tests

```bash
cd Hackaton2-phase2

# Install test dependencies
pip install pytest pytest-cov httpx

# Run tests
pytest

# Run with coverage
pytest --cov=backend --cov-report=html

# View coverage report
open htmlcov/index.html
```

### Frontend Tests

```bash
cd Hackaton2-phase2/frontend

# Install test dependencies
npm install --save-dev jest @testing-library/react

# Run tests
npm test

# Run with coverage
npm test -- --coverage
```

### Integration Tests

```bash
# Deploy to Minikube
helm install todo-app todo-chat-bot/

# Wait for pods
kubectl wait --for=condition=ready pod --all --timeout=300s

# Test endpoints
MINIKUBE_IP=$(minikube ip)
curl http://$MINIKUBE_IP:30800/
curl http://$MINIKUBE_IP:30300/

# Test user registration
curl -X POST http://$MINIKUBE_IP:30800/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","name":"Test User","password":"test123"}'
```

## 🔧 Troubleshooting

### Common Issues

#### Pods Not Starting

```bash
# Check pod status
kubectl get pods

# Describe pod for details
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>

# Common causes:
# - Image pull errors (check ImagePullPolicy)
# - Resource limits too low
# - Health check failures
# - Configuration errors
```

#### Cannot Access Services

```bash
# Verify services
kubectl get services

# Check Minikube IP
minikube ip

# Test service connectivity
kubectl run -it --rm debug --image=busybox --restart=Never -- sh
# Inside pod:
wget -O- http://backend-service:7860/
wget -O- http://frontend-service:3000/

# Check NodePort range
# NodePorts must be 30000-32767
```

#### Database Connection Issues

```bash
# Check PostgreSQL pod
kubectl logs deployment/postgres

# Verify PVC is bound
kubectl get pvc

# Test database connection
kubectl exec -it deployment/postgres -- psql -U user -d todo_app

# Check environment variables
kubectl describe deployment backend | grep -A 10 Environment
```

#### Image Build Failures

```bash
# Ensure using Minikube's Docker
eval $(minikube docker-env)

# Check Docker is working
docker ps

# Rebuild with no cache
docker build --no-cache -t hackhaton2-phase2-backend:latest .

# Check Dockerfile syntax
docker build --check -t test .
```

#### Helm Installation Errors

```bash
# Lint chart
helm lint todo-chat-bot/

# Dry run to check templates
helm install todo-app todo-chat-bot/ --dry-run --debug

# Check values
helm show values todo-chat-bot/

# Uninstall and reinstall
helm uninstall todo-app
helm install todo-app todo-chat-bot/
```

### Getting Help

1. **Check Logs**: Always start with `kubectl logs`
2. **Describe Resources**: Use `kubectl describe` for detailed info
3. **Check Events**: `kubectl get events --sort-by='.lastTimestamp'`
4. **Verify Configuration**: Review values.yaml and templates
5. **Consult Documentation**: See docs in `specs/` directory

## 🤝 Contributing

We welcome contributions! Please follow these guidelines:

### Development Workflow

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Make your changes**
4. **Test thoroughly**
5. **Commit with clear messages**: `git commit -m 'Add amazing feature'`
6. **Push to your fork**: `git push origin feature/amazing-feature`
7. **Open a Pull Request**

### Code Standards

- Follow the project constitution (`.specify/memory/constitution.md`)
- Write tests for new features
- Update documentation
- Follow existing code style
- Add comments for complex logic

### Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

Types: feat, fix, docs, style, refactor, test, chore

## 📖 Documentation

### Available Documentation

- **[Constitution](. specify/memory/constitution.md)** - Project principles and standards
- **[Specification](specs/kubernetes-deployment/spec.md)** - Feature requirements
- **[Implementation Plan](specs/kubernetes-deployment/plan.md)** - Architecture and decisions
- **[Tasks](specs/kubernetes-deployment/tasks.md)** - Detailed implementation tasks
- **[PHR](history/prompts/kubernetes-deployment/)** - Prompt history records
- **[Deployment Guide](todo-chat-bot/README.md)** - Kubernetes deployment instructions

### External Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Next.js Documentation](https://nextjs.org/docs)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Helm Documentation](https://helm.sh/docs/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Authors

- **Development Team** - Initial work and implementation
- **Contributors** - See contributors list

## 🙏 Acknowledgments

- FastAPI for the excellent Python web framework
- Next.js team for the React framework
- Kubernetes and Helm communities
- All contributors and supporters

---

**Built with ❤️ using FastAPI, Next.js, and Kubernetes**

For questions or support, please open an issue on GitHub.
