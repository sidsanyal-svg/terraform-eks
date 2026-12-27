# terraform-eks

A sample repository to create an Amazon EKS cluster, along with its VPC, on AWS using Terraform.

## Prerequisites

### 1. Install the AWS CLI

The AWS CLI's `aws configure` command is used to connect Terraform with AWS.

Installation guide: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

### 2. Install Terraform

Installation guide: https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli

### 3. Connect Terraform with AWS

Run the following command and provide your AWS security credentials:

```bash
aws configure
```

> Never commit AWS credentials to the repository.

## Usage

Clone the repository, then run the following from the project folder.

### 1. Initialize Terraform

Downloads the required modules and providers.

```bash
terraform init
```

### 2. Review the plan (optional, recommended)

Shows what Terraform will create.

```bash
terraform plan
```

### 3. Create the EKS cluster and VPC

```bash
terraform apply
```

### 4. Clean up

The cluster and its networking incur AWS charges. Destroy them when you're done:

```bash
terraform destroy
```

## Troubleshooting: `NodeCreationFailure`

After `terraform apply`, the EC2 instances launched, but the node group ended in `CREATE_FAILED`:

```
NodeCreationFailure: Unhealthy nodes in the kubernetes cluster
```

This happened while creating a new cluster with version 21.31.0 of the `terraform-aws-eks` module. The missing piece was this block inside `module "eks"`:

```hcl
addons = {
  vpc-cni = {
    before_compute = true
  }
  kube-proxy = {}
  coredns    = {}
}
```

With module version 20.8.4, a setup like this didn't need the block, because EKS installed these networking add-ons by default. In 21.x, `bootstrap_self_managed_addons` is hardcoded to `false`, so add-ons should be managed through the EKS add-ons API, which the module uses. To avoid forcing cluster re-creation on upgrades, the module now ignores this setting for existing clusters.

### Key takeaways

- In 21.x, declare your core add-ons explicitly.
- Set `before_compute = true` for VPC CNI, so it's in place before the nodes.
- Read the upgrade guide before a major version jump, even for a brand-new cluster.
- Code that worked on an older module version isn't guaranteed to work on a newer one.
- Run `terraform plan` and review it carefully before upgrading an existing cluster.

Upgrade guide: https://github.com/terraform-aws-modules/terraform-aws-eks/blob/master/docs/UPGRADE-21.0.md
