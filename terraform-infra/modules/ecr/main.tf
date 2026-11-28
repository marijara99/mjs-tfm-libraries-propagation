## ECR REPOSITORY OF EACH IMAGE

resource "aws_ecr_repository" "this" {
  for_each = toset(var.repository_names)

  name                 = each.value
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "tfm-dev-ecr-${each.value}"
  }
}

## LIFECYCLE POLICY: KEEP ONLY THE MOST RECENT IMAGES

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = aws_ecr_repository.this

  repository = each.value.name

  policy = <<EOF
  {
    "rules": [
      {
        "rulePriority": 1,
        "description": "Keep only the last ${var.max_image_count} images",
        "selection": {
          "tagStatus": "any",
          "countType": "imageCountMoreThan",
          "countNumber": ${var.max_image_count}
        },
        "action": {
          "type": "expire"
        }
      }
    ]
  }
  EOF
}
