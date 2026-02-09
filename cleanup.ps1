# Todo Chat Bot - Cleanup Script for Windows
# Run this script to uninstall the application and clean up resources

param(
    [switch]$DeletePVC,
    [switch]$StopMinikube,
    [switch]$DeleteMinikube,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

Write-Info "=========================================="
Write-Info "Todo Chat Bot - Cleanup Script"
Write-Info "=========================================="
Write-Info ""

# Confirm cleanup
if (-not $Force) {
    $confirm = Read-Host "This will uninstall the application. Continue? (y/N)"
    if ($confirm -ne "y" -and $confirm -ne "Y") {
        Write-Info "Cleanup cancelled."
        exit 0
    }
}

# Uninstall Helm release
Write-Info "Step 1: Uninstalling Helm release..."
$release = helm list -q | Select-String "todo-app"
if ($release) {
    helm uninstall todo-app
    Write-Success "✓ Helm release uninstalled"
} else {
    Write-Warning "⚠ No Helm release found"
}

Write-Info ""

# Wait for resources to be deleted
Write-Info "Step 2: Waiting for resources to be deleted..."
Start-Sleep -Seconds 5

# Check remaining resources
$pods = kubectl get pods --no-headers 2>$null
if ($pods) {
    Write-Warning "⚠ Some pods still exist:"
    kubectl get pods
} else {
    Write-Success "✓ All pods deleted"
}

Write-Info ""

# Delete PVC if requested
if ($DeletePVC) {
    Write-Info "Step 3: Deleting Persistent Volume Claim..."
    $pvc = kubectl get pvc postgres-pvc --no-headers 2>$null
    if ($pvc) {
        kubectl delete pvc postgres-pvc
        Write-Success "✓ PVC deleted (data will be lost)"
    } else {
        Write-Warning "⚠ No PVC found"
    }
} else {
    Write-Warning "⚠ Keeping PVC (use --DeletePVC to remove)"
    Write-Info "  To delete manually: kubectl delete pvc postgres-pvc"
}

Write-Info ""

# Stop Minikube if requested
if ($StopMinikube) {
    Write-Info "Step 4: Stopping Minikube..."
    minikube stop
    Write-Success "✓ Minikube stopped"
} else {
    Write-Info "Minikube is still running (use --StopMinikube to stop)"
}

Write-Info ""

# Delete Minikube if requested
if ($DeleteMinikube) {
    Write-Warning "Step 5: Deleting Minikube cluster..."
    $confirm = Read-Host "This will delete the entire Minikube cluster. Continue? (y/N)"
    if ($confirm -eq "y" -or $confirm -eq "Y") {
        minikube delete
        Write-Success "✓ Minikube cluster deleted"
    } else {
        Write-Info "Minikube deletion cancelled"
    }
}

Write-Info ""
Write-Info "=========================================="
Write-Success "Cleanup Complete!"
Write-Info "=========================================="
Write-Info ""
Write-Info "Summary:"
Write-Info "  - Helm release: Uninstalled"
if ($DeletePVC) {
    Write-Info "  - PVC: Deleted"
} else {
    Write-Info "  - PVC: Retained"
}
if ($StopMinikube) {
    Write-Info "  - Minikube: Stopped"
} elseif ($DeleteMinikube) {
    Write-Info "  - Minikube: Deleted"
} else {
    Write-Info "  - Minikube: Running"
}
Write-Info ""
Write-Info "To redeploy, run: .\deploy.ps1"
Write-Info ""
