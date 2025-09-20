# Kubernetes Deployment for CampusLearn

## Prerequisites
- Kubernetes cluster (minikube, EKS, GKE, AKS)
- kubectl configured
- Docker registry access

## Setup Instructions

### 1. Create namespace
```bash
kubectl create namespace campuslearn
```

### 2. Deploy database
```bash
kubectl apply -f kubernetes/database/
```

### 3. Deploy backend services
```bash
kubectl apply -f kubernetes/backend/
```

### 4. Deploy frontend
```bash
kubectl apply -f kubernetes/frontend/
```

### 5. Deploy ingress
```bash
kubectl apply -f kubernetes/ingress/
```

### 6. Check deployment status
```bash
kubectl get pods -n campuslearn
kubectl get services -n campuslearn
```

## Access the Application

Once deployed, you can access the application at:
- Frontend: http://campuslearn.local (or your configured domain)
- API Health: http://campuslearn.local/health

## Scaling

To scale services:
```bash
kubectl scale deployment auth-service --replicas=3 -n campuslearn
kubectl scale deployment course-service --replicas=3 -n campuslearn
kubectl scale deployment frontend --replicas=2 -n campuslearn
```

## Monitoring

Check logs:
```bash
kubectl logs -f deployment/auth-service -n campuslearn
kubectl logs -f deployment/course-service -n campuslearn
kubectl logs -f deployment/frontend -n campuslearn
```

## Cleanup

To remove all resources:
```bash
kubectl delete namespace campuslearn
```