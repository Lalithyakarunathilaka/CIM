# CloudMart Jira Board: Task Division

This document translates the CloudMart implementation gaps into descriptive Jira tasks. The work is divided into 5 Epics, each assigned to a specific team member. This format is ready to be imported or manually copied into Jira, Trello, or any agile project management tool.

---

## Epic 1: Cloud Infrastructure & Platform Security
**Assignee:** Member 1 (Infrastructure & Security Architect)
**Description:** Provision the underlying AWS infrastructure using Terraform and establish base Kubernetes security configurations.

### Task 1.1: Provision AWS Infrastructure via Terraform
* **Description:** Write and apply Terraform modules to provision the base AWS infrastructure, including a VPC, EKS Cluster, RDS PostgreSQL instance, DynamoDB table, and SQS queue.
* **Acceptance Criteria:**
  * `terraform apply` succeeds without manual intervention.
  * EKS cluster `cloudmart-cluster` is active and accessible via `kubectl`.
  * Infrastructure outputs (cluster endpoint, RDS endpoint, etc.) are successfully generated.

### Task 1.2: Configure Kubernetes Namespaces, ConfigMaps, and Secrets
* **Description:** Create the base Kubernetes environments (`cloudmart-prod`, `cloudmart-staging`). Configure ConfigMaps for application settings and deploy Kubernetes Secrets for database passwords and JWT secrets.
* **Acceptance Criteria:**
  * ConfigMaps and Secrets are successfully applied to the cluster.
  * Secrets are opaque and securely injected into the necessary pods as environment variables.

### Task 1.3: Implement IAM Roles for Service Accounts (IRSA)
* **Description:** Configure Kubernetes Service Accounts with AWS IAM roles (IRSA) to allow pods to securely interact with AWS services (DynamoDB, SQS, SES) without hardcoded access keys.
* **Acceptance Criteria:**
  * `product-service-sa`, `order-service-sa`, and `notification-service-sa` are created.
  * Pods can access their respective AWS resources without `.env` files containing AWS credentials.

### Task 1.4: Implement Kubernetes Network Policies
* **Description:** Secure inter-service communication by implementing a default-deny network policy, explicitly allowing only necessary traffic (e.g., frontend to backend, order to product).
* **Acceptance Criteria:**
  * Default deny-all policy is applied to `cloudmart-prod`.
  * Specific ingress rules allow the React frontend to reach backend APIs.
  * Backend services cannot be accessed directly from the public internet.

### Task 1.5: Draft Disaster Recovery Plan Documentation
* **Description:** Write the official Disaster Recovery (DR) plan detailing self-healing, failover strategies, and RTO/RPO objectives.
* **Acceptance Criteria:**
  * `docs/disaster-recovery.md` is committed to the repository.

---

## Epic 2: Core Backend Services & Persistence
**Assignee:** Member 2 (Python Backend & Database Specialist)
**Description:** Implement cloud database adapters for Python microservices and establish authentication security.

### Task 2.1: Implement DynamoDB Adapter for Product Service
* **Description:** Replace the in-memory product store with an Amazon DynamoDB adapter using `boto3`. 
* **Acceptance Criteria:**
  * Product CRUD operations successfully persist to DynamoDB.
  * Category filtering and keyword search are functional against the DynamoDB table.
  * Stock check and decrement operations use conditional updates to prevent race conditions.

### Task 2.2: Implement PostgreSQL Adapter for User Service
* **Description:** Replace the in-memory user store with a PostgreSQL adapter (`psycopg2`) connecting to the AWS RDS instance.
* **Acceptance Criteria:**
  * The schema is automatically initialized on the first connection.
  * User registration and profile updates persist securely in the RDS database.

### Task 2.3: Implement JWT Authentication & Bcrypt Hashing
* **Description:** Secure the `user-service` by implementing Bcrypt for password hashing and PyJWT for generating and validating authentication tokens.
* **Acceptance Criteria:**
  * Plaintext passwords are never logged or stored.
  * The `/auth/login` endpoint returns a valid, expiring JWT.
  * Profile endpoints correctly enforce the `@require_auth` decorator.

### Task 2.4: Develop Pytest Suites for Python Services
* **Description:** Write comprehensive unit tests for `product-service` and `user-service`.
* **Acceptance Criteria:**
  * Tests can be executed via `pytest`.
  * Tests run successfully using the in-memory adapters (for fast execution in CI).

### Task 2.5: Draft ADR - User Database Selection
* **Description:** Write an Architecture Decision Record (ADR) justifying the choice of PostgreSQL (RDS) for the User Service.
* **Acceptance Criteria:**
  * `docs/adr/ADR-002-user-database.md` is committed to the repository.

---

## Epic 3: Async Messaging & Order Processing
**Assignee:** Member 3 (Messaging & Integration Engineer)
**Description:** Implement the asynchronous event-driven architecture using Amazon SQS and SES.

### Task 3.1: Implement SQS Publisher for Order Service
* **Description:** Update the `order-service` to publish `ORDER_CREATED` and `ORDER_STATUS_CHANGED` events to an Amazon SQS queue using the AWS SDK for Node.js.
* **Acceptance Criteria:**
  * Order creation successfully pushes a JSON payload to the SQS queue.
  * The implementation uses FIFO deduplication if a FIFO queue is provisioned.

### Task 3.2: Implement Synchronous Stock Validation
* **Description:** Ensure the `order-service` synchronously calls the `product-service` to validate and decrement stock before finalizing an order.
* **Acceptance Criteria:**
  * Orders are rejected (409 Conflict) if stock is insufficient.
  * Successful orders reliably decrement the stock count via HTTP requests to `product-service`.

### Task 3.3: Implement SQS Consumer & SES Email in Notification Service
* **Description:** Refactor the `notification-service` to long-poll the Amazon SQS queue for events and send emails using Amazon Simple Email Service (SES).
* **Acceptance Criteria:**
  * The service polls SQS using `ReceiveMessageCommand` with a 20s `WaitTimeSeconds`.
  * Processed messages are deleted from the queue.
  * Emails are successfully dispatched via AWS SES to the customer's address.

### Task 3.4: Develop Jest Suites for Node.js Services
* **Description:** Write unit and HTTP integration tests (using Supertest) for the `order-service` and `notification-service`.
* **Acceptance Criteria:**
  * Tests execute successfully via `npm test`.
  * External dependencies (SQS, Axios) are properly mocked.

### Task 3.5: Draft ADR - Deployment Strategy
* **Description:** Write an ADR justifying the chosen Kubernetes Deployment strategy (e.g., RollingUpdate vs Recreate).
* **Acceptance Criteria:**
  * `docs/adr/ADR-003-deployment-strategy.md` is committed to the repository.

---

## Epic 4: CI/CD & DevSecOps
**Assignee:** Member 4 (DevOps & Automation Specialist)
**Description:** Automate the build, scan, push, and deployment pipelines via GitHub Actions.

### Task 4.1: Develop Multi-Service Build & Push Workflow
* **Description:** Create a GitHub Actions CI pipeline (`ci-cd.yml`) that triggers on pushes to `main`/`develop`, building Docker images for all 5 services.
* **Acceptance Criteria:**
  * Pipeline successfully builds images and pushes them to Amazon ECR.
  * Images are tagged with the Git SHA.

### Task 4.2: Integrate Trivy Vulnerability Scanning
* **Description:** Add Aqua Security's Trivy scanner to the CI pipeline to block deployments containing critical OS or library vulnerabilities.
* **Acceptance Criteria:**
  * Pipeline includes a Trivy action step for each built image.
  * The build fails (`exit-code: 1`) if `CRITICAL` vulnerabilities are found.

### Task 4.3: Implement Continuous Deployment to EKS
* **Description:** Extend the GitHub Actions pipeline to automatically deploy updated manifests to the Amazon EKS cluster.
* **Acceptance Criteria:**
  * Pipeline uses AWS credentials to update the `kubeconfig`.
  * `kubectl apply -f k8s/` is executed automatically.
  * Pipeline waits for `rollout status` to confirm deployment success.

### Task 4.4: Implement Kubernetes Manifest Validation
* **Description:** Add a pipeline step to validate all Kubernetes YAML files using `kubeconform` before attempting deployment.
* **Acceptance Criteria:**
  * Invalid YAML files cause the pipeline to fail before `kubectl apply` is run.

### Task 4.5: Draft Cost Analysis Report
* **Description:** Calculate the estimated monthly AWS costs for the deployed architecture (EKS, EC2, RDS, ALB).
* **Acceptance Criteria:**
  * `docs/cost-analysis.md` is committed, detailing estimated spending and optimization strategies.

---

## Epic 5: Frontend Delivery & Orchestration
**Assignee:** Member 5 (Frontend & Scaling Engineer)
**Description:** Configure the UI delivery mechanism, base Kubernetes manifests, and autoscaling rules.

### Task 5.1: Configure Nginx Reverse Proxy for Frontend
* **Description:** Update the `nginx.conf` in the React frontend to serve the built SPA and proxy `/api/*` requests to the internal ClusterIP services of the backend APIs.
* **Acceptance Criteria:**
  * Nginx successfully routes `/api/products`, `/api/orders`, and `/api/users` to `http://product-service:8001`, etc.
  * SPA routing works correctly without 404 errors on page refresh.

### Task 5.2: Create Kubernetes Deployments and Services
* **Description:** Write the core `Deployment` and `Service` YAML manifests for frontend, product, order, user, and notification services.
* **Acceptance Criteria:**
  * All pods start successfully with configured Liveness and Readiness probes.
  * Resource limits/requests (CPU/Memory) are properly defined for all containers.

### Task 5.3: Implement AWS ALB Ingress for Public Traffic
* **Description:** Create an `Ingress` resource utilizing the AWS Load Balancer Controller to expose the frontend service to the internet.
* **Acceptance Criteria:**
  * An Application Load Balancer (ALB) is automatically provisioned.
  * The frontend is accessible via the ALB's public DNS name.

### Task 5.4: Configure Horizontal Pod Autoscalers (HPA)
* **Description:** Implement `HorizontalPodAutoscaler` manifests for the `order-service` and `product-service` to handle traffic spikes.
* **Acceptance Criteria:**
  * HPAs are configured to target 60% CPU utilization.
  * Minimum replicas = 2, Maximum replicas = 5 (or 6).

### Task 5.5: Draft ADR - Node Instance Type Selection
* **Description:** Write an ADR evaluating and selecting the appropriate EC2 instance type (e.g., `t3.medium`) for the EKS worker nodes.
* **Acceptance Criteria:**
  * `docs/adr/ADR-001-node-type.md` is committed to the repository.
