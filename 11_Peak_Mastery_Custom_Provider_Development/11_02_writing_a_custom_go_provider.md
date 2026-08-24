# 11.02 Writing a Custom Go Provider from Scratch (Step-by-Step) 🛠️🚀

> **"A complete guide to building, compiling, and testing a custom Go provider that talks directly to Terraform Core over gRPC."**

---

## 1. Project Directory Structure

```
custom_provider_project/
├── go.mod
├── go.sum
├── main.go               # Entrypoint: sets up gRPC server via providerserver.Serve()
├── provider.go           # Implements provider.Provider
└── resource_server.go    # Implements resource.Resource with CRUD logic
```

---

## 2. Step 1: Initialize the Go Module

```bash
mkdir -p terraform-provider-dummy
cd terraform-provider-dummy
go mod init terraform-provider-dummy
go get github.com/hashicorp/terraform-plugin-framework
go get github.com/hashicorp/terraform-plugin-framework/providerserver
```

---

## 3. Step 2: The `main.go` Entrypoint

```go
package main

import (
	"context"
	"flag"
	"log"

	"github.com/hashicorp/terraform-plugin-framework/providerserver"
)

func main() {
	var debug bool
	flag.BoolVar(&debug, "debug", false, "set to true to run the provider with support for debuggers like delve")
	flag.Parse()

	opts := providerserver.ServeOpts{
		Address: "registry.terraform.io/custom/dummy",
		Debug:   debug,
	}

	err := providerserver.Serve(context.Background(), NewDummyProvider, opts)
	if err != nil {
		log.Fatal(err.Error())
	}
}
```

---

## 4. Step 3: Compiling & Testing Locally

```bash
# 1. Compile the provider binary
go build -o /tmp/tf-dev-bin/terraform-provider-dummy

# 2. Configure dev_overrides in ~/.terraformrc
cat << 'EOF' > ~/.terraformrc
provider_installation {
  dev_overrides {
    "custom/dummy" = "/tmp/tf-dev-bin"
  }
  direct {}
}
EOF

# 3. Create a test Terraform configuration
cat << 'EOF' > test.tf
terraform {
  required_providers {
    dummy = {
      source = "custom/dummy"
    }
  }
}

resource "dummy_server" "my_server" {
  name          = "production-api"
  instance_size = "large"
}
EOF

# 4. Plan and Apply (Notice no "terraform init" required with dev_overrides!)
terraform plan
terraform apply -auto-approve
```

---

## 5. What You Have Accomplished

By compiling this provider:
1. You wrote a gRPC service implementing Protocol v6.
2. You defined an AST schema with Go type constraints.
3. You received requests from Terraform Core, allocated IDs, and wrote them to `.tfstate`.
4. You have achieved complete first-principles mastery of the entire Terraform ecosystem.
