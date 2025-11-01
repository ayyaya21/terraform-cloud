# variables.tf

variable "region" {
  description = "AWS region"
  default     = "us-east-1"
}

variable "project_name" {
  description = "check-in-easy"
  default     = "check-in-easy"
}

variable "my_ip" {
  description = "Your local IP for SSH access (e.g., '123.123.123.123/32')"
  type        = string
  default     = "49.228.34.236/32"
}

# --- GitHub Vars ---
variable "github_connection_arn" {
  description = "ARN of the CodeStar connection to GitHub (Must be created manually)"
  type        = string
  default     = "arn:aws:codeconnections:us-east-1:911723817708:connection/ebbf23e2-c4e5-4f2a-9465-7204807bcb04"
}

variable "github_owner" {
  description = "Your GitHub username or organization"
  type        = string
  default     = "ayyaya21"
}

variable "github_repo" {
  description = "Your GitHub repository name"
  type        = string
  default     = "check-in-easy"
}

variable "github_branch" {
  description = "Branch to trigger the pipeline from"
  default     = "main"
}

# --- Docker Hub Vars ---
variable "dockerhub_secret_arn" {
  description = "ARN of the AWS Secrets Manager secret for Docker Hub (Must be created manually)"
  type        = string
  default     = "arn:aws:secretsmanager:us-east-1:911723817708:secret:docker-hub-creds-tTfclk"
}

variable "dockerhub_repo_name" {
  description = "Your Docker Hub repo (e.g., 'username/repo-name')"
  type        = string
  default     = "ayyaya21/check-in-easy"
}

# --- Container Vars ---
variable "container_name" {
  description = "Name of the container (must match buildspec.yml)"
  default     = "my-app-container"
}

variable "container_port" {
  description = "Port the app runs on *inside* the container"
  default     = 3000
}

variable "app_secrets_arn" {
  description = "ARN of the Secrets Manager secret for the application ENVs"
  type        = string
  default     = "arn:aws:secretsmanager:us-east-1:911723817708:secret:ecs-deploy-RZngA7" 
}
