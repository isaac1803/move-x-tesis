resource "aws_iam_role" "frontend-role" {
  name = "frontend-server-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
    
}


resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly_1" {
  role      = aws_iam_role.frontend-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "CloudWatchFullAccess_1" {
  role      = aws_iam_role.frontend-role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

resource "aws_iam_role_policy_attachment" "AmazonSSMManagedInstanceCore_1" {
  role      = aws_iam_role.frontend-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "frontend_ec2_profile" {
  name = "frontend_ec2_profile"
  role = aws_iam_role.frontend-role.name
}

# -----------------------------BACKEND-SERVER-IAM----------------------------------

resource "aws_iam_role" "backend-role" {
  name = "backend-server-role"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
    
}


resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly_23" {
  role      = aws_iam_role.backend-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "CloudWatchFullAccess_2" {
  role      = aws_iam_role.backend-role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

resource "aws_iam_role_policy_attachment" "AmazonSSMManagedInstanceCore_2" {
  role      = aws_iam_role.backend-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "backend_ec2_profile" {
  name = "backend_ec2_profile"
  role = aws_iam_role.backend-role.name
}