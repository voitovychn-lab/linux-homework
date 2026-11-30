terraform {
  backend "s3" {
    bucket         = "nazar-voitovych-terraform-state-lesson-5"
    key            = "final-project/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}