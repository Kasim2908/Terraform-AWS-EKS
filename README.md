# Terraform AWS EKS Cluster

This project provisions a production-ready Amazon EKS (Elastic Kubernetes Service) cluster on AWS using Terraform with VPC networking, managed node groups, and security configurations.

## Architecture

- **VPC**: Custom VPC with public and private subnets across multiple availability zones
- **EKS Cluster**: Kubernetes 1.31 cluster with OIDC provider for IRSA
- **Node Groups**: EKS managed node group with Amazon Linux 2 instances
- **Security**: Security groups with restricted ingress rules

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- AWS account with permissions to create EKS, VPC, EC2, and IAM resources
- [kubectl](https://kubernetes.io/docs/tasks/tools/) for cluster management

## Project Structure

```
.
├── provider.tf          # Terraform and AWS provider configuration
├── vpc.tf              # VPC, subnets, NAT gateway, and networking
├── eks.tf              # EKS cluster and managed node group configuration
├── security-group.tf   # Security group rules for the cluster
├── variable.tf         # Input variables
├── output.tf           # Output values
└── README.md           # This file
```

## Resources Created

### Networking
- 1 VPC with CIDR `10.0.0.0/16`
- 2 Public subnets (`10.0.0.0/24`, `10.0.1.0/24`)
- 2 Private subnets (`10.0.2.0/24`, `10.0.3.0/24`)
- 1 NAT Gateway (single NAT for cost optimization)
- Internet Gateway
- Route tables and associations

### EKS Cluster
- EKS Control Plane (Kubernetes 1.31)
- OIDC provider for IAM roles for service accounts (IRSA)
- Managed node group with 2-3 t3.medium instances
- Cluster endpoint with public access

### Security
- Security group with HTTPS (443) access from VPC CIDR
- Egress allowed to all destinations
- Kubernetes RBAC enabled by default

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| aws_region | AWS region to deploy resources | string | `ap-south-1` | no |
| vpc_name | Name of the VPC | string | `eks-vpc` | no |
| vpc_cidr | CIDR block for the VPC | string | `10.0.0.0/16` | no |
| eks_cluster_name | Name of the EKS cluster | string | `eks-cluster` | no |
| sg_name | Name of the security group | string | `aws-eks-sg` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_name | The name of the EKS cluster |
| cluster_endpoint | The endpoint URL for the EKS cluster API server |
| cluster_security_group_id | Security group ID attached to the EKS cluster |
| region | AWS region where resources are deployed |
| oidc_provider_arn | ARN of the OIDC provider for IRSA |

## Usage

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Terraform-AWS-EKS
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review the Plan

```bash
terraform plan
```

### 4. Apply the Configuration

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### 5. Configure kubectl

After the cluster is created, configure kubectl to interact with your cluster:

```bash
aws eks update-kubeconfig --region ap-south-1 --name eks-cluster
```

### 6. Verify the Cluster

```bash
kubectl get nodes
kubectl get pods -A
```

## Customization

### Change AWS Region

Create a `terraform.tfvars` file:

```hcl
aws_region = "us-east-1"
```

### Modify Cluster Configuration

Edit `eks.tf` to customize:
- Kubernetes version
- Node instance types
- Node group size (min, max, desired)
- AMI type

### Adjust Network Configuration

Edit `vpc.tf` to modify:
- VPC CIDR range
- Subnet configurations
- NAT gateway settings (single vs. multi-AZ)

## Cost Considerations

**Estimated Monthly Cost**: ~$150-200 USD

- EKS Control Plane: ~$73/month
- EC2 Instances (2x t3.medium): ~$60/month
- NAT Gateway: ~$32/month
- Data transfer and storage: Variable

**Cost Optimization Tips**:
- Use single NAT gateway (already configured)
- Consider Spot instances for non-production workloads
- Use smaller instance types for development
- Enable cluster autoscaler for dynamic scaling

## Security Best Practices

✅ **Implemented**:
- Private subnets for worker nodes
- Security groups with restricted ingress
- IRSA enabled for pod-level IAM permissions
- VPC with DNS support enabled

⚠️ **Recommended Enhancements**:
- Enable EKS cluster logging
- Implement network policies
- Use AWS Secrets Manager for sensitive data
- Enable encryption at rest for EKS secrets
- Implement pod security standards
- Use private endpoint access for production

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

Type `yes` when prompted. This will remove all AWS resources created by this project.

## Troubleshooting

### Issue: Insufficient Capacity

**Error**: `InsufficientInstanceCapacity`

**Solution**: Change instance type or try a different availability zone.

### Issue: kubectl Connection Timeout

**Error**: `Unable to connect to the server`

**Solution**: 
1. Verify cluster endpoint is accessible
2. Check security group rules
3. Update kubeconfig: `aws eks update-kubeconfig --region <region> --name <cluster-name>`

### Issue: Node Group Not Ready

**Solution**:
1. Check IAM roles and policies
2. Verify subnet tags for Kubernetes
3. Review CloudWatch logs for the node group

## Module Versions

- **terraform-aws-modules/vpc/aws**: ~> 5.0
- **terraform-aws-modules/eks/aws**: ~> 20.0
- **AWS Provider**: ~> 5.0

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues and questions:
- Open an issue in the repository
- Check [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- Review [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## Additional Resources

- [EKS Best Practices Guide](https://aws.github.io/aws-eks-best-practices/)
- [Terraform EKS Module Documentation](https://registry.terraform.io/modules/terraform-aws-modules/eks/aws/latest)
- [Kubernetes Documentation](https://kubernetes.io/docs/home/)
- [AWS VPC Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-best-practices.html)
