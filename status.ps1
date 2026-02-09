# Todo Chat Bot - Status Check Script for Windows
# Run this script to check the status of your deployment

$ErrorActionPreference = "Continue"

function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

Write-Info "=========================================="
Write-Info "Todo Chat Bot - Status Check"
Write-Info "=========================================="
Write-Info ""

# Check Minikube status
Write-Info "Minikube Status:"
Write-Info "----------------------------------------"
try {
    $minikubeStatus = minikube status 2>$null
    if ($minikubeStatus -match "Running") {
        Write-Success "✓ Minikube is running"
        $minikubeIP = minikube ip
        Write-Info "  IP Address: $minikubeIP"
    } else {
        Write-Warning "⚠ Minikube is not running"
        Write-Info "  Start with: minikube start"
    }
} catch {
    Write-Error "✗ Cannot check Minikube status"
}

Write-Info ""

# Check Helm release
Write-Info "Helm Release:"
Write-Info "----------------------------------------"
$release = helm list 2>$null | Select-String "todo-app"
if ($release) {
    Write-Success "✓ Helm release 'todo-app' is installed"
    helm list | Select-String "todo-app"
} else {
    Write-Warning "⚠ Helm release 'todo-app' not found"
    Write-Info "  Deploy with: .\deploy.ps1"
}

Write-Info ""

# Check Pods
Write-Info "Pods Status:"
Write-Info "----------------------------------------"
$pods = kubectl get pods 2>$null
if ($pods) {
    kubectl get pods
    Write-Info ""

    # Count pod statuses
    $runningPods = (kubectl get pods --no-headers 2>$null | Select-String "Running").Count
    $totalPods = (kubectl get pods --no-headers 2>$null).Count

    if ($runningPods -eq $totalPods -and $totalPods -ge 3) {
        Write-Success "✓ All pods are running ($runningPods/$totalPods)"
    } else {
        Write-Warning "⚠ Some pods are not running ($runningPods/$totalPods)"
    }
} else {
    Write-Warning "⚠ No pods found"
}

Write-Info ""

# Check Services
Write-Info "Services:"
Write-Info "----------------------------------------"
$services = kubectl get services 2>$null
if ($services) {
    kubectl get services
} else {
    Write-Warning "⚠ No services found"
}

Write-Info ""

# Check PVC
Write-Info "Persistent Volume Claims:"
Write-Info "----------------------------------------"
$pvc = kubectl get pvc 2>$null
if ($pvc) {
    kubectl get pvc

    $pvcStatus = kubectl get pvc postgres-pvc -o jsonpath='{.status.phase}' 2>$null
    if ($pvcStatus -eq "Bound") {
        Write-Success "✓ PVC is bound"
    } else {
        Write-Warning "⚠ PVC status: $pvcStatus"
    }
} else {
    Write-Warning "⚠ No PVC found"
}

Write-Info ""

# Check recent events
Write-Info "Recent Events (last 10):"
Write-Info "----------------------------------------"
kubectl get events --sort-by='.lastTimestamp' 2>$null | Select-Object -Last 10

Write-Info ""

# Access URLs
Write-Info "=========================================="
Write-Info "Access Information:"
Write-Info "=========================================="
try {
    $minikubeIP = minikube ip 2>$null
    if ($minikubeIP) {
        Write-Success "Frontend:       http://${minikubeIP}:30300"
        Write-Success "Backend API:    http://${minikubeIP}:30800/api"
        Write-Success "Backend Health: http://${minikubeIP}:30800/"
        Write-Info ""
        Write-Info "Port Forwarding (alternative):"
        Write-Info "  kubectl port-forward svc/frontend-service 3000:3000"
        Write-Info "  kubectl port-forward svc/backend-service 8000:7860"
    }
} catch {
    Write-Warning "⚠ Cannot get Minikube IP"
}

Write-Info ""

# Quick actions
Write-Info "=========================================="
Write-Info "Quick Actions:"
Write-Info "=========================================="
Write-Info "View logs:"
Write-Info "  kubectl logs -f deployment/backend"
Write-Info "  kubectl logs -f deployment/frontend"
Write-Info "  kubectl logs -f deployment/postgres"
Write-Info ""
Write-Info "Restart deployment:"
Write-Info "  kubectl rollout restart deployment/backend"
Write-Info ""
Write-Info "Describe pod:"
Write-Info "  kubectl describe pod <pod-name>"
Write-Info ""
Write-Info "Uninstall:"
Write-Info "  .\cleanup.ps1"
Write-Info ""
