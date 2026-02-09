.PHONY: help install build deploy clean test lint format

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Development
install: ## Install all dependencies
	@echo "Installing backend dependencies..."
	cd ../Hackaton2-phase2 && pip install -r requirements.txt
	@echo "Installing frontend dependencies..."
	cd ../Hackaton2-phase2/frontend && npm install

dev-backend: ## Run backend in development mode
	cd ../Hackaton2-phase2 && uvicorn backend.main:app --reload --host 0.0.0.0 --port 7860

dev-frontend: ## Run frontend in development mode
	cd ../Hackaton2-phase2/frontend && npm run dev

dev-db: ## Start PostgreSQL in Docker
	docker run -d --name postgres-dev -e POSTGRES_DB=todo_app -e POSTGRES_USER=user -e POSTGRES_PASSWORD=password -p 5432:5432 postgres:15

# Docker
build-images: ## Build Docker images in Minikube
	@echo "Configuring Docker environment..."
	eval $$(minikube docker-env) && \
	cd ../Hackaton2-phase2 && \
	docker build -t hackhaton2-phase2-backend:latest . && \
	cd frontend && \
	docker build -t hackhaton2-phase2-frontend:latest .

# Kubernetes
k8s-start: ## Start Minikube
	minikube start --cpus=4 --memory=8192

k8s-stop: ## Stop Minikube
	minikube stop

k8s-delete: ## Delete Minikube cluster
	minikube delete

# Helm
helm-lint: ## Lint Helm chart
	helm lint todo-chat-bot/

helm-install: ## Install Helm chart
	helm install todo-app todo-chat-bot/

helm-upgrade: ## Upgrade Helm release
	helm upgrade todo-app todo-chat-bot/

helm-uninstall: ## Uninstall Helm release
	helm uninstall todo-app

helm-template: ## Show rendered Helm templates
	helm template todo-app todo-chat-bot/

# Deployment
deploy: k8s-start build-images helm-install ## Full deployment (start Minikube, build images, install Helm chart)
	@echo "Deployment complete!"
	@echo "Getting Minikube IP..."
	@minikube ip
	@echo "Frontend: http://$$(minikube ip):30300"
	@echo "Backend: http://$$(minikube ip):30800/api"

redeploy: build-images helm-upgrade ## Rebuild images and upgrade Helm release
	@echo "Redeployment complete!"

# Kubernetes utilities
k8s-status: ## Show Kubernetes resources status
	@echo "=== Pods ==="
	kubectl get pods
	@echo "\n=== Services ==="
	kubectl get services
	@echo "\n=== PVC ==="
	kubectl get pvc

k8s-logs-backend: ## Show backend logs
	kubectl logs -f deployment/backend

k8s-logs-frontend: ## Show frontend logs
	kubectl logs -f deployment/frontend

k8s-logs-postgres: ## Show postgres logs
	kubectl logs -f deployment/postgres

k8s-describe-pods: ## Describe all pods
	kubectl describe pods

k8s-events: ## Show recent events
	kubectl get events --sort-by='.lastTimestamp'

# Testing
test-backend: ## Run backend tests
	cd ../Hackaton2-phase2 && pytest

test-frontend: ## Run frontend tests
	cd ../Hackaton2-phase2/frontend && npm test

test: test-backend test-frontend ## Run all tests

# Code Quality
lint-backend: ## Lint backend code
	cd ../Hackaton2-phase2 && flake8 backend/

lint-frontend: ## Lint frontend code
	cd ../Hackaton2-phase2/frontend && npm run lint

lint: lint-backend lint-frontend ## Lint all code

format-backend: ## Format backend code
	cd ../Hackaton2-phase2 && black backend/

format-frontend: ## Format frontend code
	cd ../Hackaton2-phase2/frontend && npm run format

format: format-backend format-frontend ## Format all code

# Cleanup
clean-docker: ## Remove Docker images
	docker rmi hackhaton2-phase2-backend:latest hackhaton2-phase2-frontend:latest || true

clean-k8s: helm-uninstall ## Clean Kubernetes resources
	kubectl delete pvc postgres-pvc || true

clean: clean-k8s clean-docker ## Clean all resources

# Database
db-shell: ## Connect to PostgreSQL shell
	kubectl exec -it deployment/postgres -- psql -U user -d todo_app

db-backup: ## Backup database
	kubectl exec deployment/postgres -- pg_dump -U user todo_app > backup_$$(date +%Y%m%d_%H%M%S).sql

# Monitoring
watch-pods: ## Watch pod status
	kubectl get pods -w

port-forward-frontend: ## Port forward frontend to localhost:3000
	kubectl port-forward svc/frontend-service 3000:3000

port-forward-backend: ## Port forward backend to localhost:8000
	kubectl port-forward svc/backend-service 8000:7860

# Documentation
docs: ## Generate documentation
	@echo "Documentation available at:"
	@echo "  - README.md"
	@echo "  - specs/kubernetes-deployment/spec.md"
	@echo "  - specs/kubernetes-deployment/plan.md"
	@echo "  - specs/kubernetes-deployment/tasks.md"
	@echo "  - .specify/memory/constitution.md"
