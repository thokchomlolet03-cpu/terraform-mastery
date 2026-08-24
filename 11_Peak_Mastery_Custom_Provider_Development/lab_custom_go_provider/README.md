# Module 11 Lab: Writing & Testing a Custom Go Provider Plugin 🔌💻

## 🎯 Lab Objectives
1. Build a functional, standalone Go executable that implements HashiCorp's **Protocol v6** provider interface (`terraform-plugin-framework`).
2. Implement schema validation, physical ID allocation (`Create`), state refresh (`Read`), and lifecycle destruction (`Delete`) in Go.
3. Configure an isolated local development override (`dev_overrides`) to instruct Terraform Core to talk directly to your custom binary over local gRPC IPC without changing personal Terraform settings.
4. Execute `terraform plan` and `terraform apply` against your custom provider with zero external cloud dependencies.

---

## 🛠️ Step-by-Step Execution Guide

### Step 1: Inspect the Go Provider Code
Open `main.go`. Trace how:
- `DummyProvider` registers the `dummy_server` resource.
- `DummyServerResource.Create()` parses the HCL plan AST, allocates a physical ID (`srv-xxxx`), and sets the state database model.

### Step 2: Compile the Binary
```bash
/usr/local/bin/go build -o bin/terraform-provider-dummy main.go
chmod +x bin/terraform-provider-dummy
```

### Step 3: Configure `dev_overrides`
Tell Terraform to use your local binary without overwriting `~/.terraformrc`:
```bash
CLI_CONFIG_FILE="$(mktemp)"
cat << EOF > "$CLI_CONFIG_FILE"
provider_installation {
  dev_overrides {
    "custom/dummy" = "$(pwd)/bin"
  }
  direct {}
}
EOF
export TF_CLI_CONFIG_FILE="$CLI_CONFIG_FILE"
```

Remove the temporary file after the session: `rm -f "$TF_CLI_CONFIG_FILE"`.

### Step 4: Run Terraform with Custom Provider
```bash
cd test_config
terraform plan
terraform apply -auto-approve
```

- Observe how Core bypasses registry downloads and executes your Go binary as an OS child process via gRPC!

---

## 🧪 Automated Test Harness
```bash
chmod +x verify.sh
./verify.sh
```
