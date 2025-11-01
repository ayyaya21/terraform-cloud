# codepipeline.tf

# --- 1. S3 Bucket สำหรับเก็บ Artifacts ---
resource "aws_s3_bucket" "codepipeline_artifacts" {
  bucket = "${var.project_name}-pipeline-artifacts-${random_id.id.hex}"
  force_destroy = true
}

resource "random_id" "id" {
  byte_length = 8
}

# --- 2. CodeBuild Project (โรงงาน) ---
resource "aws_codebuild_project" "main" {
  name          = "${var.project_name}-build"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = "15"

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:5.0" # หรือ 6.0, 7.0
    type                        = "LINUX_CONTAINER"
    privileged_mode             = true # !!! สำคัญมากสำหรับ Docker
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "AWS_REGION"
      value = var.region
    }
    environment_variable {
      name  = "DOCKER_HUB_SECRET_ARN"
      value = var.dockerhub_secret_arn
    }
    environment_variable {
      name  = "DOCKER_HUB_REPO_NAME"
      value = var.dockerhub_repo_name
    }
    environment_variable {
      name  = "CONTAINER_NAME"
      value = var.container_name
    }
    environment_variable {
      name  = "IMAGE_TAG"
      value = "latest" # Pipeline จะ Override ค่านี้
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec.yml" # ต้องมีไฟล์นี้ใน GitHub
  }

  # ให้ CodeBuild รันใน VPC เพื่อความปลอดภัย
  vpc_config {
    vpc_id             = aws_vpc.main.id
    subnets            = [aws_subnet.private_1.id, aws_subnet.private_2.id]
    security_group_ids = [aws_security_group.ecs_worker.id]
  }
}

# --- 3. CodePipeline (ผู้จัดการ) ---
resource "aws_codepipeline" "main" {
  name     = "${var.project_name}-pipeline"
  role_arn = aws_iam_role.codepipeline_role.arn

  artifact_store {
    location = aws_s3_bucket.codepipeline_artifacts.bucket
    type     = "S3"
  }

  # --- STAGE 1: SOURCE ---
  stage {
    name = "Source"
    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["SourceOutput"]

      configuration = {
        ConnectionArn    = var.github_connection_arn
        FullRepositoryId = "${var.github_owner}/${var.github_repo}"
        BranchName       = var.github_branch
      }
    }
  }

  # --- STAGE 2: BUILD ---
  stage {
    name = "Build"
    action {
      name             = "Build"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["SourceOutput"]
      output_artifacts = ["BuildOutput"]

      configuration = {
        ProjectName = aws_codebuild_project.main.name
        EnvironmentVariables = jsonencode([
          {
            name  = "IMAGE_TAG",
            value = "#{codepipeline.PipelineExecutionId}" # Override tag 'latest'
          }
        ])
      }
    }
  }

  # --- STAGE 3: DEPLOY ---
  stage {
    name = "Deploy"
    action {
      name            = "Deploy"
      category        = "Deploy"
      owner           = "AWS"
      provider        = "ECS"
      version         = "1"
      input_artifacts = ["BuildOutput"]

      configuration = {
        ClusterName = aws_ecs_cluster.main.name
        ServiceName = aws_ecs_service.main.name
        FileName    = "imagedefinitions.json"
      }
    }
  }
}