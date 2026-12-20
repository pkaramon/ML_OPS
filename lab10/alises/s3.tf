# s3.tf

# uses default provider configuration
resource "aws_s3_bucket" "my_bucket" {
  bucket = "pkaramon-lab10-aliases-us-east-1"
  tags = {
    Name = "my-bucket"
  }
}

# alias provider specified, it will use its configuration
resource "aws_s3_bucket" "my_bucket_us_west_2" {
  bucket   = "pkaramon-lab10-aliases-us-west-2"
  provider = aws.us_west_2
  tags = {
    Name = "my-bucket"
  }
}
