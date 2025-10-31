resource "aws_s3_bucket" "front" {
  bucket = "front-rede-partes.com.co"
}

resource "aws_s3_bucket_website_configuration" "front_website" {
  bucket = aws_s3_bucket.front.bucket

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

/* resource "aws_s3_bucket_policy" "front_policy" {
  bucket = aws_s3_bucket.front.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action = "s3:GetObject"
        Resource = "${aws_s3_bucket.front.arn}/*"
      }
    ]
  })
} */

