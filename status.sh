#!/bin/bash
# Todo Chat Bot - Status Check Script for Linux/Mac
# Run this script to check the status of your deployment

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

success() { echo -e "${GREEN}✓ $1${NC}"; }
info() { echo -e "${CYAN}$1${NC}"; }
warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
error() { echo -e "${RED}✗ $1${NC}"; }

info "=========================================="
info "Todo Chat Bot - Status Check"
info "=========================================="
echo ""

# Check Minikube status
info "Minikube Status:"
info "----------------------------------------"
if minikube status | grep -q "Running"; then
    success "Minikube is running"
    MINIKUBE_IP=$(minikube ip)
    info "  IP Address: $MINIKUBE_IP"
else
    warning "Minikube is not running"
    info "  Start with: minikube start"
fi

echo ""

# Check Helm release
info "Helm Release:"
info "----------------------------------------"
if helm list | grep -q "todo-app"; then
    success "Helm release 'todo-app' is installed"
    helm list | grep "todo-app"
else
    warning "Helm release 'todo-app' not found"
    info "  Deploy with: bash deploy.sh"
fi

echo ""

# Check Pods
info "Pods Status:"
info "----------------------------------------"
if kubectl get pods &>/dev/null; then
    kubectl get pods
    echo ""

    # Count pod statuses
    RUNNING_PODS=$(kubectl get pods --no-headers 2>/dev/null | grep -c "Running" || echo "0")
    TOTAL_PODS=$(kubectl get pods --no-headers 2>/dev/null | wc -l || echo "0")

    if [ "$RUNNING_PODS" -eq "$TOTAL_PODS" ] && [ "$TOTAL_PODS" -ge 3 ]; then
        success "All pods are running ($RUNNING_PODS/$TOTAL_PODS)"
    else
        warning "Some pods are not running ($RUNNING_PODS/$TOTAL_PODS)"
    fi
else
    warning "No pods found"
fi

echo ""

# Check Services
info "Services:"
info "----------------------------------------"
if kubectl get services &>/dev/null; then
    kubectl get services
else
    warning "No services found"
fi

echo ""

# Check PVC
info "Persistent Volume Claims:"
info "----------------------------------------"
if kubectl get pvc &>/dev/null; then
    kubectl get pvc

    PVC_STATUS=$(kubectl get pvc postgres-pvc -o jsonpath='{.status.phase}' 2>/dev/null || echo "NotFound")
    if [ "$PVC_STATUS" = "Bound" ]; then
        success "PVC is bound"
    else
        warning "PVC status: $PVC_STATUS"
    fi
else
    warning "No PVC found"
fi

echo ""

# Check recent events
info "Recent Events (last 10):"
info "----------------------------------------"
kubectl get events --sort-by='.lastTimestamp' 2>/dev/null | tail -n 10

echo ""

# Access URLs
info "=========================================="
info "Access Information:"
info "=========================================="
if command -v minikube &> /dev/null && minikube status | grep -q "Running"; then
    MINIKUBE_IP=$(minikube ip)
    success "Frontend:       http://${MINIKUBE_IP}:30300"
    success "Backend API:    http://${MINIKUBE_IP}:30800/api"
    success "Backend Health: http://${MINIKUBE_IP}:30800/"
    echo ""
    info "Port Forwarding (alternative):"
    info "  kubectl port-forward svc/frontend-service 3000:3000"
    info "  kubectl port-forward svc/backend-service 8000:7860"
else
    warning "Cannot get Minikube IP"
fi

echo ""

# Quick actions
info "=========================================="
info "Quick Actions:"
info "=========================================="
info "View logs:"
info "  kubectl logs -f deployment/backend"
info "  kubectl logs -f deployment/frontend"
info "  kubectl logs -f deployment/postgres"
echo ""
info "Restart deployment:"
info "  kubectl rollout restart deployment/backend"
echo ""
info "Describe pod:"
info "  kubectl describe pod <pod-name>"
echo ""
info "Uninstall:"
info "  bash cleanup.sh"
echo ""
