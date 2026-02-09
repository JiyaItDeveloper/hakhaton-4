# Todo Chat Bot - Quick Start Script
# This script provides a menu-driven interface for common operations

$ErrorActionPreference = "Stop"

function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

function Show-Menu {
    Clear-Host
    Write-Info "=========================================="
    Write-Info "   Todo Chat Bot - Quick Start Menu"
    Write-Info "=========================================="
    Write-Info ""
    Write-Info "Deployment:"
    Write-Info "  1. Full Deployment (Start Minikube + Build + Deploy)"
    Write-Info "  2. Deploy Only (Skip Minikube start and image build)"
    Write-Info "  3. Rebuild Images and Redeploy"
    Write-Info ""
    Write-Info "Status & Monitoring:"
    Write-Info "  4. Check Status"
    Write-Info "  5. View Backend Logs"
    Write-Info "  6. View Frontend Logs"
    Write-Info "  7. View Database Logs"
    Write-Info "  8. Watch Pods"
    Write-Info ""
    Write-Info "Access:"
    Write-Info "  9. Open Frontend in Browser"
    Write-Info " 10. Port Forward Frontend (localhost:3000)"
    Write-Info " 11. Port Forward Backend (localhost:8000)"
    Write-Info " 12. Get Access URLs"
    Write-Info ""
    Write-Info "Maintenance:"
    Write-Info " 13. Restart Backend"
    Write-Info " 14. Restart Frontend"
    Write-Info " 15. Restart Database"
    Write-Info " 16. Database Shell"
    Write-Info ""
    Write-Info "Cleanup:"
    Write-Info " 17. Uninstall Application"
    Write-Info " 18. Full Cleanup (including PVC)"
    Write-Info " 19. Stop Minikube"
    Write-Info " 20. Delete Minikube Cluster"
    Write-Info ""
    Write-Info "  0. Exit"
    Write-Info ""
    Write-Info "=========================================="
}

function Wait-ForKeyPress {
    Write-Info ""
    Write-Host "Press any key to continue..." -NoNewline
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    Write-Host ""
}

while ($true) {
    Show-Menu
    $choice = Read-Host "Enter your choice"

    switch ($choice) {
        "1" {
            Write-Info "Starting full deployment..."
            .\deploy.ps1
            Wait-ForKeyPress
        }
        "2" {
            Write-Info "Deploying (skipping Minikube start and image build)..."
            .\deploy.ps1 -SkipMinikubeStart -SkipImageBuild
            Wait-ForKeyPress
        }
        "3" {
            Write-Info "Rebuilding images and redeploying..."
            minikube docker-env | Invoke-Expression
            cd ..\Hackaton2-phase2
            docker build -t hackhaton2-phase2-backend:latest .
            cd frontend
            docker build -t hackhaton2-phase2-frontend:latest .
            cd ..\..\hackhaton-2-phase4\todo-chat-bot
            helm upgrade todo-app .
            Write-Success "✓ Redeployment complete"
            Wait-ForKeyPress
        }
        "4" {
            .\status.ps1
            Wait-ForKeyPress
        }
        "5" {
            Write-Info "Viewing backend logs (Ctrl+C to exit)..."
            kubectl logs -f deployment/backend
            Wait-ForKeyPress
        }
        "6" {
            Write-Info "Viewing frontend logs (Ctrl+C to exit)..."
            kubectl logs -f deployment/frontend
            Wait-ForKeyPress
        }
        "7" {
            Write-Info "Viewing database logs (Ctrl+C to exit)..."
            kubectl logs -f deployment/postgres
            Wait-ForKeyPress
        }
        "8" {
            Write-Info "Watching pods (Ctrl+C to exit)..."
            kubectl get pods -w
            Wait-ForKeyPress
        }
        "9" {
            $minikubeIP = minikube ip
            Write-Info "Opening frontend at http://${minikubeIP}:30300"
            Start-Process "http://${minikubeIP}:30300"
            Wait-ForKeyPress
        }
        "10" {
            Write-Info "Port forwarding frontend to localhost:3000"
            Write-Warning "Press Ctrl+C to stop port forwarding"
            kubectl port-forward svc/frontend-service 3000:3000
            Wait-ForKeyPress
        }
        "11" {
            Write-Info "Port forwarding backend to localhost:8000"
            Write-Warning "Press Ctrl+C to stop port forwarding"
            kubectl port-forward svc/backend-service 8000:7860
            Wait-ForKeyPress
        }
        "12" {
            $minikubeIP = minikube ip
            Write-Info "Access URLs:"
            Write-Success "  Frontend:       http://${minikubeIP}:30300"
            Write-Success "  Backend API:    http://${minikubeIP}:30800/api"
            Write-Success "  Backend Health: http://${minikubeIP}:30800/"
            Wait-ForKeyPress
        }
        "13" {
            Write-Info "Restarting backend..."
            kubectl rollout restart deployment/backend
            Write-Success "✓ Backend restart initiated"
            Wait-ForKeyPress
        }
        "14" {
            Write-Info "Restarting frontend..."
            kubectl rollout restart deployment/frontend
            Write-Success "✓ Frontend restart initiated"
            Wait-ForKeyPress
        }
        "15" {
            Write-Info "Restarting database..."
            kubectl rollout restart deployment/postgres
            Write-Success "✓ Database restart initiated"
            Wait-ForKeyPress
        }
        "16" {
            Write-Info "Opening database shell..."
            kubectl exec -it deployment/postgres -- psql -U user -d todo_app
            Wait-ForKeyPress
        }
        "17" {
            .\cleanup.ps1
            Wait-ForKeyPress
        }
        "18" {
            .\cleanup.ps1 -DeletePVC -Force
            Wait-ForKeyPress
        }
        "19" {
            Write-Info "Stopping Minikube..."
            minikube stop
            Write-Success "✓ Minikube stopped"
            Wait-ForKeyPress
        }
        "20" {
            $confirm = Read-Host "Delete entire Minikube cluster? (y/N)"
            if ($confirm -eq "y" -or $confirm -eq "Y") {
                minikube delete
                Write-Success "✓ Minikube cluster deleted"
            }
            Wait-ForKeyPress
        }
        "0" {
            Write-Info "Goodbye!"
            exit 0
        }
        default {
            Write-Warning "Invalid choice. Please try again."
            Start-Sleep -Seconds 2
        }
    }
}
