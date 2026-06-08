# CloudMart Disaster Recovery Plan

## Objective
Ensure CloudMart services can recover quickly from failures, outages, or infrastructure issues.

## Recovery Strategies

### Kubernetes Self-Healing
Kubernetes automatically recreates failed pods and maintains desired replica counts.

### Multiple Replicas
Critical services run with multiple replicas to improve availability.

### Rolling Updates
Rolling deployments reduce downtime during updates.

### AWS Managed Services
AWS EKS and ECR provide highly available managed infrastructure.

### Backup Strategy
- Store source code in GitHub
- Store Docker images in ECR
- Use database backups for persistent data
- Maintain Infrastructure as Code configurations

## Failure Scenarios

### Pod Failure
Kubernetes automatically recreates failed pods.

### Node Failure
Pods are rescheduled to healthy worker nodes.

### Application Failure
Liveness probes restart unhealthy containers.

### Region Failure
Future improvement: deploy multi-region architecture.

## Recovery Time Objective (RTO)
**Target: 4 Hours**
*Justification:* As a retail startup, a 4-hour downtime is acceptable for non-critical updates but represents a significant revenue loss if exceeded. This target allows for EKS cluster recovery and DNS propagation if a full regional failover is required.

## Recovery Point Objective (RPO)
**Target: 15 Minutes**
*Justification:* CloudMart aims to minimize customer order loss. With RDS automated backups and DynamoDB point-in-time recovery enabled, a 15-minute data loss window ensures that only the most recent transactions might need manual reconciliation.