# Todo Chat Bot - Kubernetes Deployment

## Local Deployment Steps

### 1. Set up Minikube Docker environment and build images:
```bash
# Start Minikube (if not already running)
minikube start

# Set Docker environment to use Minikube's Docker daemon
eval $(minikube docker-env)

# Build backend image
cd ../Hackaton2-phase2
docker build -t hackhaton2-phase2-backend:latest .
```

For the frontend, you'll need to create a Dockerfile for the Next.js application:

```bash
# From the frontend directory, create a Dockerfile
cd frontend

# Create a production-ready Dockerfile for Next.js
cat > Dockerfile << EOF
FROM node:18-alpine AS base

# Install dependencies only when needed
FROM base AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

# Install dependencies based on the preferred package manager
COPY package.json yarn.lock* package-lock.json* pnpm-lock.yaml* ./
RUN \
  if [ -f yarn.lock ]; then yarn --frozen-lockfile; \
  elif [ -f package-lock.json ]; then npm ci; \
  elif [ -f pnpm-lock.yaml ]; then yarn global add pnpm && pnpm i --frozen-lockfile; \
  else echo "Lockfile not found." && exit 1; \
  fi

# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Next.js collects completely anonymous telemetry data about general usage.
# Learn more here: https://nextjs.org/telemetry
# Uncomment the following line in case you want to disable telemetry during the build.
ENV NEXT_TELEMETRY_DISABLED=1

RUN npm run build

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public

# Set the correct permission for prerendered cache
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Automatically leverage output traces to reduce image size
# https://nextjs.org/docs/advanced-features/output-file-tracing
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT=3000

CMD ["node", "server.js"]
EOF

# Build frontend image
docker build -t hackhaton2-phase2-frontend:latest .
```

### 2. Install Helm chart:
```bash
cd ../todo-chat-bot
helm install todo-app .
```

### 3. Check deployment status:
```bash
kubectl get pods
kubectl get services
kubectl get pvc
```

### 4. Access the application:
```bash
# Get Minikube IP
minikube ip

# Access the applications
# Frontend: http://<minikube-ip>:30300
# Backend: http://<minikube-ip>:30800
```

### 5. Port forwarding for easier access (optional):
```bash
# Forward frontend
kubectl port-forward svc/frontend-service 3000:3000

# Forward backend
kubectl port-forward svc/backend-service 8000:7860

# Then access at:
# Frontend: http://localhost:3000
# Backend: http://localhost:8000/api
```

### Troubleshooting:
```bash
# Check pod logs
kubectl logs -f deployment/backend
kubectl logs -f deployment/frontend
kubectl logs -f deployment/postgres

# Describe pods for detailed information
kubectl describe pod -l app=backend
kubectl describe pod -l app=frontend
kubectl describe pod -l app=postgres
```

### Uninstall:
```bash
helm uninstall todo-app
```

### Reset Minikube (if needed):
```bash
minikube delete
minikube start
```