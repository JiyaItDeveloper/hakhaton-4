# Todo Chat Bot - Complete Deployment Script for Windows
# Run this script in PowerShell as Administrator

param(
    [switch]$SkipMinikubeStart,
    [switch]$SkipImageBuild,
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"

# Colors for output
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

Write-Info "=========================================="
Write-Info "Todo Chat Bot - Minikube Deployment"
Write-Info "=========================================="
Write-Info ""

# Check prerequisites
Write-Info "Step 1: Checking prerequisites..."

# Check Minikube
try {
    $minikubeVersion = minikube version --short 2>$null
    Write-Success "✓ Minikube installed: $minikubeVersion"
} catch {
    Write-Error "✗ Minikube not found. Please install from: https://minikube.sigs.k8s.io/docs/start/"
    exit 1
}

# Check Docker
try {
    $dockerVersion = docker --version
    Write-Success "✓ Docker installed: $dockerVersion"
} catch {
    Write-Error "✗ Docker not found. Please install Docker Desktop"
    exit 1
}

# Check Helm
try {
    $helmVersion = helm version --short
    Write-Success "✓ Helm installed: $helmVersion"
} catch {
    Write-Error "✗ Helm not found. Please install from: https://helm.sh/docs/intro/install/"
    exit 1
}

# Check kubectl
try {
    $kubectlVersion = kubectl version --client --short 2>$null
    Write-Success "✓ kubectl installed: $kubectlVersion"
} catch {
    Write-Error "✗ kubectl not found. Please install kubectl"
    exit 1
}

Write-Info ""

# Start Minikube
if (-not $SkipMinikubeStart) {
    Write-Info "Step 2: Starting Minikube..."

    $minikubeStatus = minikube status 2>$null
    if ($minikubeStatus -match "Running") {
        Write-Success "✓ Minikube is already running"
    } else {
        Write-Info "Starting Minikube (this may take 2-3 minutes)..."
        minikube start --cpus=4 --memory=8192 --disk-size=20g
        if ($LASTEXITCODE -eq 0) {
            Write-Success "✓ Minikube started successfully"
        } else {
            Write-Error "✗ Failed to start Minikube"
            exit 1
        }
    }
} else {
    Write-Warning "Skipping Minikube start (--SkipMinikubeStart flag)"
}

Write-Info ""

# Configure Docker environment
Write-Info "Step 3: Configuring Docker environment..."
minikube docker-env | Invoke-Expression
if ($LASTEXITCODE -eq 0) {
    Write-Success "✓ Docker environment configured for Minikube"
} else {
    Write-Error "✗ Failed to configure Docker environment"
    exit 1
}

Write-Info ""

# Build images
if (-not $SkipImageBuild) {
    Write-Info "Step 4: Building Docker images..."

    # Build backend
    Write-Info "Building backend image..."
    Push-Location "..\Hackaton2-phase2"
    docker build -t hackhaton2-phase2-backend:latest .
    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ Backend image built successfully"
    } else {
        Write-Error "✗ Failed to build backend image"
        Pop-Location
        exit 1
    }
    Pop-Location

    # Build frontend
    Write-Info "Building frontend image..."
    Push-Location "..\Hackaton2-phase2\frontend"
    docker build -t hackhaton2-phase2-frontend:latest .
    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ Frontend image built successfully"
    } else {
        Write-Error "✗ Failed to build frontend image"
        Pop-Location
        exit 1
    }
    Pop-Location
} else {
    Write-Warning "Skipping image build (--SkipImageBuild flag)"
}

Write-Info ""

# Verify images
Write-Info "Step 5: Verifying Docker images..."
$backendImage = docker images hackhaton2-phase2-backend:latest --format "{{.Repository}}:{{.Tag}}"
$frontendImage = docker images hackhaton2-phase2-frontend:latest --format "{{.Repository}}:{{.Tag}}"

if ($backendImage) {
    Write-Success "✓ Backend image found: $backendImage"
} else {
    Write-Error "✗ Backend image not found"
    exit 1
}

if ($frontendImage) {
    Write-Success "✓ Frontend image found: $frontendImage"
} else {
    Write-Error "✗ Frontend image not found"
    exit 1
}

Write-Info ""

# Lint Helm chart
Write-Info "Step 6: Validating Helm chart..."
Push-Location "todo-chat-bot"
helm lint .
if ($LASTEXITCODE -eq 0) {
    Write-Success "✓ Helm chart is valid"
} else {
    Write-Error "✗ Helm chart validation failed"
    Pop-Location
    exit 1
}
Pop-Location

Write-Info ""

# Deploy with Helm
Write-Info "Step 7: Deploying application with Helm..."

# Check if release already exists
$existingRelease = helm list -q | Select-String "todo-app"
if ($existingRelease) {
    Write-Warning "Release 'todo-app' already exists. Upgrading..."
    Push-Location "todo-chat-bot"
    helm upgrade todo-app .
    Pop-Location
    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ Application upgraded successfully"
    } else {
        Write-Error "✗ Failed to upgrade application"
        exit 1
    }
} else {
    Push-Location "todo-chat-bot"
    helm install todo-app .
    Pop-Location
    if ($LASTEXITCODE -eq 0) {
        Write-Success "✓ Application deployed successfully"
    } else {
        Write-Error "✗ Failed to deploy application"
        exit 1
    }
}

Write-Info ""

# Wait for pods to be ready
Write-Info "Step 8: Waiting for pods to be ready..."
Write-Info "This may take 1-2 minutes..."

$maxWaitTime = 300  # 5 minutes
$waitInterval = 5
$elapsedTime = 0

while ($elapsedTime -lt $maxWaitTime) {
    $pods = kubectl get pods -o json | ConvertFrom-Json
    $allReady = $true

    foreach ($pod in $pods.items) {
        $podName = $pod.metadata.name
        $ready = $false

        foreach ($condition in $pod.status.conditions) {
            if ($condition.type -eq "Ready" -and $condition.status -eq "True") {
                $ready = $true
                break
            }
        }

        if (-not $ready) {
            $allReady = $false
            break
        }
    }

    if ($allReady -and $pods.items.Count -ge 3) {
        Write-Success "✓ All pods are ready!"
        break
    }

    Write-Info "Waiting for pods... ($elapsedTime seconds elapsed)"
    Start-Sleep -Seconds $waitInterval
    $elapsedTime += $waitInterval
}

if ($elapsedTime -ge $maxWaitTime) {
    Write-Warning "⚠ Pods did not become ready within $maxWaitTime seconds"
    Write-Info "Check pod status with: kubectl get pods"
}

Write-Info ""

# Display deployment status
Write-Info "Step 9: Deployment Status"
Write-Info "=========================================="
Write-Info ""

Write-Info "Pods:"
kubectl get pods

Write-Info ""
Write-Info "Services:"
kubectl get services

Write-Info ""
Write-Info "Persistent Volume Claims:"
kubectl get pvc

Write-Info ""

# Get access URLs
$minikubeIP = minikube ip
Write-Info "=========================================="
Write-Success "Deployment Complete!"
Write-Info "=========================================="
Write-Info ""
Write-Info "Access your application at:"
Write-Success "  Frontend:      http://${minikubeIP}:30300"
Write-Success "  Backend API:   http://${minikubeIP}:30800/api"
Write-Success "  Backend Health: http://${minikubeIP}:30800/"
Write-Info ""
Write-Info "Alternative access via port forwarding:"
Write-Info "  kubectl port-forward svc/frontend-service 3000:3000"
Write-Info "  kubectl port-forward svc/backend-service 8000:7860"
Write-Info ""
Write-Info "Useful commands:"
Write-Info "  Check logs:     kubectl logs -f deployment/backend"
Write-Info "  Check status:   kubectl get pods"
Write-Info "  Uninstall:      helm uninstall todo-app"
Write-Info ""

# Open browser
$openBrowser = Read-Host "Open frontend in browser? (Y/n)"
if ($openBrowser -ne "n" -and $openBrowser -ne "N") {
    Start-Process "http://${minikubeIP}:30300"
}

Write-Success "Deployment script completed successfully!"
