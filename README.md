# Complete Application Deployment using Kubernetes Components

This repository demonstrates how to use various Kubernetes components to deploy a simple application consisting of MongoDB and Mongo Express. It's a practical implementation aimed at validating my growing knowledge in DevOps.

## Tutorial Reference

This project is based on the [Kubernetes Tutorial](https://www.youtube.com/watch?v=EQNO_kM96Mo&list=PLy7NrYWoggjwPggqtFsI_zMAwvG0SqYCb&index=23) from [Tech World with Nana](https://www.youtube.com/@TechWorldwithNana).

## How to Use

To set up and deploy the application, follow these steps:

1. **Install K3d** if you haven't already.
2. Run the `create.sh` script to create the cluster.
3. Deploy the application using the provided Kubernetes manifests with the command `kubectl apply -k k8s/base`.
4. Access the application via the forwarded port `30001`.

## Implementation Details

The implementation was done on my personal machine, using a simulated environment with K3d to create a Kubernetes cluster.

### Cluster Setup

- The cluster is created using the `create.sh` script.
- The cluster consists of:
  - 1 server node
  - 2 agent nodes
- A port forward is set up to map port `30001:30001`.
- A label `role=agent` is added to both agent nodes to ensure that pods are scheduled only on the agents, simulating a more realistic production environment.

## Configuration Management with Kustomize

To manage and organize the order of Kubernetes resource application, a `kustomization.yaml` file was created.

### Secrets

The deployment process starts with the creation of Kubernetes secrets, defined in `secrets/secret.yaml`. This file stores sensitive values such as:

- MongoDB username and password
- Mongo Express username and password (used to access the Mongo Express web interface)

By leveraging `kustomize`, the resources are applied in a structured and maintainable way, ensuring secrets are created before the dependent components are deployed.

### ConfigMaps

Next, a Kubernetes ConfigMap is created to provide non-sensitive configuration data to the application.  
The file `configmaps/configmap.yaml` defines a key-value pair used by the deployments:

- `database_url`: specifies the internal Kubernetes service name (`mongodb-service`) that points to the MongoDB instance.

This approach separates configuration from container images, making the application more flexible and easier to adapt across different environments.

### MongoDB Deployment

The `deployments/mongodb-deployment.yaml` file defines the MongoDB Deployment.  

- **Replicas**: 1 (a single instance of MongoDB is deployed for simplicity).  
- **Node Scheduling**: The `nodeSelector` ensures that the MongoDB pod runs only on nodes labeled with `role=agent`.  
- **Container**: Runs the official `mongo` image, exposing port `27017`.  
- **Environment Variables**: The root username and password are injected securely from the Kubernetes secret `mongodb-secret`.  

This setup ensures that the database runs in a controlled environment with credentials securely managed through Kubernetes Secrets.

### Mongo Express Deployment

The `deployments/mongo-express-deployment.yaml` file defines the Mongo Express Deployment, which provides a web-based interface to interact with the MongoDB database.  

- **Node Scheduling**: The pod is scheduled only on nodes labeled with `role=agent`.  
- **Container**: Runs the official `mongo-express` image, exposing port `8081`.  
- **Environment Variables**:  
  - Database credentials (`ME_CONFIG_MONGODB_ADMINUSERNAME` and `ME_CONFIG_MONGODB_ADMINPASSWORD`) are injected from the `mongodb-secret`.  
  - Database server URL (`ME_CONFIG_MONGODB_SERVER`) is injected from the `mongodb-configmap`.  
  - Basic authentication is enabled (`ME_CONFIG_BASICAUTH=true`) using credentials from the secret (`ME_CONFIG_BASICAUTH_USERNAME` and `ME_CONFIG_BASICAUTH_PASSWORD`).  

This deployment ensures that Mongo Express securely connects to the MongoDB instance and provides a protected web interface for managing the database.

### MongoDB Service

The `services/mongodb-service.yaml` file defines a Kubernetes Service to expose the MongoDB deployment internally within the cluster.  

- **Type**: `ClusterIP` — the service is accessible only within the Kubernetes cluster.  
- **Selector**: Targets pods labeled with `app=mongodb`.  
- **Ports**: Maps port `27017` on the service to port `27017` on the MongoDB pods.  

This service allows other components, like Mongo Express, to communicate with the MongoDB deployment reliably using a stable internal DNS name (`mongodb-service`).

### Mongo Express Service

The `services/mongo-express-service.yaml` file defines a Kubernetes Service to expose the Mongo Express deployment externally.  

- **Type**: `NodePort` — the service is accessible from outside the cluster via a node port.  
- **Selector**: Targets pods labeled with `app=mongo-express`.  
- **Ports**: Maps port `8081` on the service to port `8081` on the Mongo Express pods, and exposes it externally on node port `30001`.  

This service allows you to access the Mongo Express web interface through the host machine using the forwarded port `30001`.

---

More details and improvements will be added soon.
