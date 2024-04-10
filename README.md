
# GCP Networking Infrastructure Setup with Terraform

This repository contains Terraform configurations to set up networking infrastructure on Google Cloud Platform (GCP).

## Prerequisites

- [Google Cloud Platform](https://cloud.google.com/): Create an account.
- [Terraform](https://www.terraform.io/downloads.html): Installing Terraform on  local machine.
- [Google Cloud SDK (gcloud)](https://cloud.google.com/sdk/docs/install): Installing the Google Cloud SDK.

## Set Up GCP Account

1. Create a Google Cloud Platform account.
2. Create a new GCP project.

## Enable Compute Engine API

Enable the Compute Engine API in your GCP project. This API is necessary for creating and running virtual machines on Google Cloud Platform.

## Download and Install Terraform

1. Download Terraform from the official website: [Terraform Downloads](https://www.terraform.io/downloads.html).
2. Install Terraform following the instructions provided for the respective OS.

## Install and Set Up gcloud CLI

1. Download and install the [Google Cloud SDK](https://cloud.google.com/sdk/docs/install).
2. Initialize the SDK using the following command:

    ```bash
    gcloud init
    ```

   Follow the prompts to authenticate and set up default project.

## Create Terraform Configuration

1. Write the Infrastructure as Code (IAC) configuration code in `main.tf`.
2. Make the configuration dynamic by including `variables.tf` and `terraform.tfvars`.

## Terraform Commands

Run the following commands in the terminal:

- `terraform init`: Initializes the Terraform configuration.
- `terraform plan`: Displays the execution plan for the infrastructure.
- `terraform apply`: Applies the changes to create the infrastructure.
- `terraform destroy`: Destroys the infrastructure. **Note: cautious, as it permanently deletes resources.**

## Terraform Workflow File

A Terraform workflow file (`terraform-validation.yml`) is included to run `terraform init` and `terraform validate` on each pull request.

## Check Status in GCP Console

1. Check  [Google Cloud Console](https://console.cloud.google.com/).
2. Navigate to the Networking section to view created VPC and subnets.

## Notes

- Ensure service account has the necessary permissions to create GCP resources.
- Be cautious while destroying infrastructure, as it will permanently delete resources.

# GCE Instance with Custom Web App Image

This repository contains Terraform scripts to deploy a Google Compute Engine (GCE) instance with a custom web app image built using Packer. The instance is provisioned in the default VPC, specifically in the "webapp" subnet.

To create the TF instance used the below references

Run the same TF commands as mentioned above in the terminal and check the VPC and instance getting created on  GCP console

# DNS and loggging

1. Updated Cloud DNS zone using Terraform to add or update A record pointing to my VM instance.
2. Created a Service Account for the Virtual Machine and attached to the compute instance.
3. Bound the Logging Admin and Monitoring Metric Writer roles to the Service Account.


# Terraform pubsub, cloud functions and subscription setup:
- `google_pubsub_topic`: Creates a Pub/Sub topic named "verify_email" for email verification.
- `google_pubsub_subscription`: Sets up a subscription for the Pub/Sub topic .
- `google_cloudfunctions_function`: Deploys a Cloud Function to handle email verification and tracking of sent emails.
- IAM policies, service account for Cloud Functions, Pub/Sub Subscription, and Pub/Sub Topic


# Autoscaling Web Application

- Utilized Terraform to set up a regional compute instance template matching the current VM deployment.
- Configured a compute health check to monitor the `/healthz` endpoint in the web application.
- Implemented a compute autoscaler to scale up instances when CPU usage exceeds 5%.
- Created a regional compute instance group manager to manage the auto-scaling resources.
- Updated firewall ingress rules to ensure that only the load balancer can access the endpoints on the virtual machines.

# Load Balancer Setup

- Established an external Application Load Balancer supporting HTTPS protocol.
- Utilized Google-managed SSL certificates for SSL/TLS termination.
- Ensured that APIs are accessible using HTTPS protocol on the default port 443.

# Cloud Key Management Service (CMEK)

- Enabled the Google Cloud Key Management Service API.

## Usage

- Created a Key Ring in the region where i deploy my resources.
- Created separate Customer-managed encryption keys (CMEK) for Virtual Machines, CloudSQL Instances, and Cloud Storage Buckets.
- Created CMEK with a 30-day rotation period.
- Used Customer-managed encryption keys (CMEK) when launching resources in Terraform.

## References

1. [TF for each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each)
   - for each for multiple VPC's.

2. [Default gateway route](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_route)
   - Default google gateway route.

3. [GCP getting started](https://developer.hashicorp.com/terraform/tutorials/gcp-get-started)
   - GCP getting started with TF.

4. [Tf Firewalls for compute](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall)
   - GCE firewalls with TF.

5. [Tf GCE instance](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance)
   - GCE instance with TF.

6. [GCE OS](https://cloud.google.com/compute/docs/images/os-details)
   - operating system in GCE.

7. [Service account in GCP](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account)
   - Service account in GCP.

8. [Roles binding to SA in GCP](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_project_iam#google_project_iam_binding)
   - Roles binding in GCP.


9. [google_pubsub_topic](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic)
   - Creates a Pub/Sub topic named "verify_email" for email verification.
10. [google_pubsub_subscription](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription)
    - Sets up a subscription for the Pub/Sub topic.
11. [google_cloudfunctions_function](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloudfunctions_function)
    - Deploys a Cloud Function to handle email verification and tracking of sent emails.

12. [Terraform Documentation for google_compute_region_instance_template](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_instance_template)
    - Refer to this documentation for setting up regional compute instance templates.

13. [Terraform Documentation for google_compute_region_autoscaler](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_autoscaler)
    - Explore this documentation for configuring compute autoscalers in regional instances.

14. [Google Cloud KMS Documentation](https://cloud.google.com/kms/docs/key-management-service)
    - Refer to the official Google Cloud Key Management Service documentation for detailed information on managing cryptographic keys for resources.

   