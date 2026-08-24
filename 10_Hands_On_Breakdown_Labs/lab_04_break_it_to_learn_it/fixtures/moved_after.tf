terraform {
  required_version = ">= 1.5.0"
}

resource "terraform_data" "current" {
  input = "stable-object"
}

moved {
  from = terraform_data.legacy
  to   = terraform_data.current
}
