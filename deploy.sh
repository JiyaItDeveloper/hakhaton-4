#!/bin/bash
# Todo Chat Bot - Complete Deployment Script for Linux/Mac
# Run this script with: bash deploy.sh

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Functions for colored output
success() { echo -e "${GREEN}✓ $1${NC}"; }
info() { echo -e "${CYAN}$1${NC}"; }
warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
error() { echo -e "${RED}✗ $1${NC}"; exit 1; }

# Parse arguments
SKIP_MINIKUBE_START=false
SKIP_IMAGE_BUILD=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-minikube-start)
            SKIP_MINIKUBE_START=true
            shift
            ;;
        --skip-image-build)
            SKIP_IMAGE_BUILD=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--skip-minikube-start] [--skip-image-build]"
            exit 1
            ;;
    esac
done

info "=========================================="
info "Todo Chat Bot - Minikube Deployment"
info "=========================================="
echo ""

# Check prerequisites
info "Step 1: Checking prerequisites..."

# Check Minikube
if command -v minikube &> /dev/null; then
    MINIKUBE_VERSION=$(minikube version --short)
    success "Minikube installed: $MINIKUBE_VERSION"
else
    error "Minikube not found. Install from: https://minikube.sigs.k8s.io/docs/start/"
fi

# Check Docker
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    success "Docker installed: $DOCKER_VERSION"
else
    error "Docker not found. Please install Docker"
fi

# Check Helm
if command -v helm &> /dev/null; then
    HELM_VERSION=$(helm version --short)
    success "Helm installed: $HELM_VERSION"
else
    error "Helm not found. Install from: https://helm.sh/docs/intro/install/"
fi

# Check kubectl
if command -v kubectl &> /dev/null; then
    KUBECTL_VERSION=$(kubectl version --client --short 2>/dev/null || kubectl version --client)
    success "kubectl installed: $KUBECTL_VERSION"
else
    error "kubectl not found. Please install kubectl"
fi

echo ""

# Start Minikube
if [ "$SKIP_MINIKUBE_START" = false ]; then
    info "Step 2: Starting Minikube..."

    if minikube status | grep -q "Running"; then
        success "Minikube is already running"
    else
        info "Starting Minikube (this may take 2-3 minutes)..."
        minikube start --cpus=4 --memory=8192 --disk-size=20g
        success "Minikube started successfully"
    fi
else
    warning "Skipping Minikube start (--skip-minikube-start flag)"
fi

echo ""

# Configure Docker environment
info "Step 3: Configuring Docker environment..."
eval $(minikube docker-env)
success "Docker environment configured for Minikube"

echo ""

# Build images
if [ "$SKIP_IMAGE_BUILD" = false ]; then
    info "Step 4: Building Docker images..."

    # Build backend
    info "Building backend image..."
    cd ../Hackaton2-phase2
    docker build -t hackhaton2-phase2-backend:latest .
    success "Backend image built successfully"

    # Build frontend
    info "Building frontend image..."
    cd frontend
    docker build -t hackhaton2-phase2-frontend:latest .
    success "Frontend image built successfully"
    cd ../..
else
    warning "Skipping image build (--skip-image-build flag)"
fi

echo ""

# Verify images
info "Step 5: Verifying Docker images..."
if docker images | grep -q "hackhaton2-phase2-backend"; then
    success "Backend image found"
else
    error "Backend image not found"
fi

if docker images | grep -q "hackhaton2-phase2-frontend"; then
    success "Frontend image found"
else
    error "Frontend image not found"
fi

echo ""

# Lint Helm chart
info "Step 6: Validating Helm chart..."
cd "hackhaton-2 phase4/todo-chat-bot" || cd todo-chat-bot
helm lint .
success "Helm chart is valid"

echo ""

# Deploy with Helm
info "Step 7: Deploying application with Helm..."

if helm list | grep -q "todo-app"; then
    warning "Release 'todo-app' already exists. Upgrading..."
    helm upgrade todo-app .
    success "Application upgraded successfully"
else
    helm install todo-app .
    success "Application deployed successfully"
fi

echo ""

# Wait for pods to be ready
info "Step 8: Waiting for pods to be ready..."
info "This may take 1-2 minutes..."

MAX_WAIT=300  # 5 minutes
WAIT_INTERVAL=5
ELAPSED=0

while [ $ELAPSED -lt $MAX_WAIT ]; do
    READY_PODS=$(kubectl get pods --no-headers 2>/dev/null | grep -c "1/1.*Running" || echo "0")
    TOTAL_PODS=$(kubectl get pods --no-headers 2>/dev/null | wc -l || echo "0")

    if [ "$READY_PODS" -ge 3 ] && [ "$TOTAL_PODS" -ge 3 ]; then
        success "All pods are ready!"
        break
    fi

    info "Waiting for pods... ($ELAPSED seconds elapsed, $READY_PODS/$TOTAL_PODS ready)"
    sleep $WAIT_INTERVAL
    ELAPSED=$((ELAPSED + WAIT_INTERVAL))
done

if [ $ELAPSED -ge $MAX_WAIT ]; then
    warning "Pods did not become ready within $MAX_WAIT seconds"
    info "Check pod status with: kubectl get pods"
fi

echo ""

# Display deployment status
info "Step 9: Deployment Status"
info "=========================================="
echo ""

info "Pods:"
kubectl get pods

echo ""
info "Services:"
kubectl get services

echo ""
info "Persistent Volume Claims:"
kubectl get pvc

echo ""

# Get access URLs
MINIKUBE_IP=$(minikube ip)
info "=========================================="
success "Deployment Complete!"
info "=========================================="
echo ""
info "Access your application at:"
success "  Frontend:       http://${MINIKUBE_IP}:30300"
success "  Backend API:    http://${MINIKUBE_IP}:30800/api"
success "  Backend Health: http://${MINIKUBE_IP}:30800/"
echo ""
info "Alternative access via port forwarding:"
info "  kubectl port-forward svc/frontend-service 3000:3000"
info "  kubectl port-forward svc/backend-service 8000:7860"
echo ""
info "Useful commands:"
info "  Check logs:     kubectl logs -f deployment/backend"
info "  Check status:   kubectl get pods"
info "  Uninstall:      helm uninstall todo-app"
echo ""

# Open browser (Linux only)
if command -v xdg-open &> /dev/null; then
    read -p "Open frontend in browser? (Y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        xdg-open "http://${MINIKUBE_IP}:30300"
    fi
elif command -v open &> /dev/null; then
    # macOS
    read -p "Open frontend in browser? (Y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        open "http://${MINIKUBE_IP}:30300"
    fi
fi

success "Deployment script completed successfully!"
