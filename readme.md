# Flask App Deployment on AWS using Terraform & Packer

## Project Overview

This project demonstrates a **complete DevOps pipeline** to deploy a Flask-based web application on AWS using Infrastructure as Code and automation tools.

It includes:

* Application development (Flask)
* AMI creation using Packer
* Infrastructure provisioning using Terraform
* Auto Scaling & Load Balancing
* Database integration (RDS)
* Secure configuration using SSM & IAM

---

### Tech Stack

* **Backend:** Python (Flask)
* **Infrastructure as Code:** Terraform
* **Image Builder:** Packer
* **Cloud Provider:** AWS
* **Database:** Amazon RDS
* **Compute:** EC2 + Auto Scaling Group
* **Load Balancer:** Application Load Balancer (ALB)
* **Configuration:** SSM Parameter Store
* **Service Manager:** systemd

---

### Flow:

* User → ALB → Auto Scaling Group (EC2 instances)
* EC2 instances run Flask app (via systemd)
* App connects to RDS database
* Secrets/config stored in SSM
* AMI prebuilt using Packer

---

### 📁 Project Structure

```
project1/
│
├── app/                    # Flask application
│   ├── app.py
│   ├── requirement.txt
│   ├── app.env
│
├── terraform/             # Infrastructure code
│   ├── network.tf
│   ├── asg.tf
│   ├── lb.tf
│   ├── rds.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── outputs.tf
│
├── flask-ami.pkr.hcl      # Packer template
├── install.sh             # App setup script
├── flask-app.service      # systemd service
└── README.md
```

---

### How It Works

* Packer builds a custom AMI:

  * Installs Python, dependencies
  * Copies Flask app
  * Configures systemd service

* Terraform provisions:

  * VPC, subnets, networking
  * Security groups
  * Load balancer
  * Auto Scaling Group (EC2 instances using AMI)
  * RDS database
  * IAM roles
  * SSM parameters

* EC2 instances:

  * Automatically start Flask app via systemd
  * Connect to RDS

---

###  Deployment Steps

#### Clone the Repository

```bash
git clone <your-repo-url>
cd project1
```

---

#### Build AMI using Packer

```bash
packer init .
packer build flask-ami.pkr.hcl
```

---

#### Configure Terraform Variables

Edit:
```
terraform/terraform.tfvars
```

Example:
```hcl
region = "ap-south-1"
instance_type = "t2.micro"
```

---

#### Initialize Terraform

```bash
cd terraform
terraform init
```

---

#### Plan & Apply Infrastructure

```bash
terraform plan
terraform apply
```

---

#### Access Application

* Use the **Load Balancer DNS**
* Open in browser:

```
http://<ALB-DNS>
```

---

### Security Features

* IAM roles for EC2 access
* Secrets stored in SSM Parameter Store
* Security groups for controlled access
* No hardcoded credentials

---

### Auto Scaling Features

* Automatically scales EC2 instances
* Health checks via Load Balancer
* High availability across subnets

---

### Systemd Service

Your app runs as a service:

```bash
sudo systemctl start flask-app
sudo systemctl status flask-app
```

---

### Environment Variables

Defined in:
```
app/app.env
```

Example:
```
DB_HOST=<rds-endpoint>
DB_USER=admin
DB_PASS=******
```

---

### Future Improvements

* Add CI/CD (GitHub Actions / Jenkins)
* Dockerize the application
* Use Kubernetes (EKS)
* Add monitoring (CloudWatch + Prometheus)


