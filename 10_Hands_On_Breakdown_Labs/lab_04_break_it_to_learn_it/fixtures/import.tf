terraform {
  required_version = ">= 1.5.0"
}

resource "terraform_data" "adopted" {
  input = "existing-object-id"
}

import {
  to = terraform_data.adopted
  id = "existing-object-id"
}
