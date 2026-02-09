#!/bin/bash
# Todo Chat Bot - Cleanup Script for Linux/Mac
# Run this script to uninstall the application and clean up resources

set -e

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

# Parse arguments
DELETE_PVC=false
STOP_MINIKUBE=false
DELETE_MINIKUBE=false
FORCE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --delete-pvc)
            DELETE_PVC=true
            shift
            ;;
        --stop-minikube)
            STOP_MINIKUBE=true
            shift
            ;;
        --delete-minikube)
            DELETE_MINIKUBE=true
            shift
            ;;
        --force)
            FORCE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--delete-pvc] [--stop-minikube] [--delete-minikube] [--force]"
            exit 1
            ;;
    esac
done

info "=========================================="
info "Todo Chat Bot - Cleanup Script"
info "=========================================="
echo ""

# Confirm cleanup
if [ "$FORCE" = false ]; then
    read -p "This will uninstall the application. Continue? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "Cleanup cancelled."
        exit 0
    fi
fi

# Uninstall Helm release
info "Step 1: Uninstalling Helm release..."
if helm list | grep -q "todo-app"; then
    helm uninstall todo-app
    success "Helm release uninstalled"
else
    warning "No Helm release found"
fi

echo ""

# Wait for resources to be deleted
info "Step 2: Waiting for resources to be deleted..."
sleep 5

# Check remaining resources
if kubectl get pods --no-headers 2>/dev/null | grep -q .; then
    warning "Some pods still exist:"
    kubectl get pods
else
    success "All pods deleted"
fi

echo ""

# Delete PVC if requested
if [ "$DELETE_PVC" = true ]; then
    info "Step 3: Deleting Persistent Volume Claim..."
    if kubectl get pvc postgres-pvc --no-headers 2>/dev/null | grep -q .; then
        kubectl delete pvc postgres-pvc
        success "PVC deleted (data will be lost)"
    else
        warning "No PVC found"
    fi
else
    warning "Keeping PVC (use --delete-pvc to remove)"
    info "  To delete manually: kubectl delete pvc postgres-pvc"
fi

echo ""

# Stop Minikube if requested
if [ "$STOP_MINIKUBE" = true ]; then
    info "Step 4: Stopping Minikube..."
    minikube stop
    success "Minikube stopped"
else
    info "Minikube is still running (use --stop-minikube to stop)"
fi

echo ""

# Delete Minikube if requested
if [ "$DELETE_MINIKUBE" = true ]; then
    warning "Step 5: Deleting Minikube cluster..."
    read -p "This will delete the entire Minikube cluster. Continue? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        minikube delete
        success "Minikube cluster deleted"
    else
        info "Minikube deletion cancelled"
    fi
fi

echo ""
info "=========================================="
success "Cleanup Complete!"
info "=========================================="
echo ""
info "Summary:"
info "  - Helm release: Uninstalled"
if [ "$DELETE_PVC" = true ]; then
    info "  - PVC: Deleted"
else
    info "  - PVC: Retained"
fi
if [ "$STOP_MINIKUBE" = true ]; then
    info "  - Minikube: Stopped"
elif [ "$DELETE_MINIKUBE" = true ]; then
    info "  - Minikube: Deleted"
else
    info "  - Minikube: Running"
fi
echo ""
info "To redeploy, run: bash deploy.sh"
echo ""
