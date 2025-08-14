# Twingate-AWS-Demo
This repository demonstrates how to create a Twingate network on AWS using **Terraform**.

## Prerequisites

Before you begin, ensure you have the following:

1. **AWS Account**: You must have an AWS account to provision resources.
2. **Postman**: Required for testing and interacting with Twingate’s API.
3. **Basic Knowledge**:
   - Understanding of **Networking**.
   - Familiarity with **Terraform** for provisioning infrastructure.

## Steps to Get Started

### 1. **Create Access Keys for AWS**

- Create **Access Key ID** and **Secret Key** in your AWS account.  
- Store them securely or create a profile in your AWS credentials file (`~/.aws/credentials`).  
  > **Note**: Do **not** store them directly in Terraform files.

### 2. **Create the API Key in Twingate**

- Log in to your **Twingate** account and create an API key.
- Make sure to **note down the Tenant Name** from the Twingate Dashboard, as you'll need this later.

### 3. **Refer to the Architecture Diagram**

- **Refer to the diagram** in the repository to understand how the network and resources are structured.

### 4. **Run Terraform Commands**

- Initialize your Terraform configuration:
  
  ```bash
  terraform init
  ```
- Review the execution plan to verify the resources that will be created:

  ```bash
   terraform plan
  ```

- Apply the Terraform configuration:
  ```bash
   terraform apply
  ```

- Alternatively, you can use the Makefile to automate the commands. Run the following to execute Terraform steps:
  ```
  make init
  make plan
  make apply
  ```

### 5. Retrieve User ID via GraphQL Query

- In main.tf, you will find a link to fetch the User ID via GraphQL using Postman.

  https://www.twingate.com/docs/getting-started-with-the-api

- Use Postman to send the query and retrieve the User ID.

- This User ID is required to configure certain parts of the setup.

### 6. Install the Twingate Client

- Based on your operating system, download and install the Twingate Client.

  Twingate Download Page:- https://www.twingate.com/download

### 7. Connect and Verify the Network

- Once the Terraform setup is complete, you should be able to connect to the Twingate network using the Twingate Client.

- Ensure that the connection works as expected by verifying that you can access the resources you’ve set up through the network.

## Additional Notes
- Make sure to secure your AWS Access Keys and Twingate API keys.

- Always review the main.tf file for configurations before applying the Terraform plan.

For any issues, refer to the Twingate documentation or Terraform documentation on how to troubleshoot the network setup.