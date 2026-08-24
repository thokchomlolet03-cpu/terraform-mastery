# 12.03 Running the Labs from Anywhere via Google Cloud Shell 💻🌍

> **"Turn any web browser into a full-scale Terraform engineering sandbox with zero local setup, zero cloud cost, and instant access."**

---

## 1. What is Google Cloud Shell?

**Google Cloud Shell** is a free, interactive bash environment provided by Google Cloud:
- **Persistent Storage**: 5 GB of persistent disk space in your `/home/username` directory that persists between sessions.
- **Pre-installed Toolchain**:
  - `terraform` (v1.5+)
  - `git`
  - `go` compiler (v1.20+)
  - `gcloud` CLI & `docker`
  - `python3`, `node`, and `gcc`
- **Zero Cost**: Available to every Google account at **$0.00/month** without requiring billing enablement.

---

## 2. Launching Cloud Shell

1. Open any web browser on your laptop, tablet, Chromebook, or smartphone.
2. Navigate to: **[https://shell.cloud.google.com](https://shell.cloud.google.com)**
3. Sign in with your Google account.
4. A full Linux terminal opens in the browser window within seconds!

---

## 3. Cloning & Running the Labs in Cloud Shell

In your Cloud Shell terminal, execute:

```bash
# 1. Clone your private or public Terraform Mastery workbook repository:
git clone https://github.com/your-username/terraform-mastery-labs.git

# 2. Change into the workbook directory:
cd "terraform-mastery-labs/Terraform Mastery"

# 3. Verify pre-installed tools:
terraform version
go version
dot -V 2>/dev/null || sudo apt-get install -y graphviz
```

---

## 4. Executing the Complete Test Suite in Cloud Shell

You can run the entire automated verification suite directly inside the browser:

```bash
# Run all 5 breakdown labs:
cd 10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture
chmod +x verify_all.sh
./verify_all.sh

# Run the Custom Go Provider lab (Module 11):
cd ../../11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider
chmod +x verify.sh
./verify.sh
```

---

## 5. Visualizing DAG Graphs from Cloud Shell

When you generate DAG images like `dag_graph.png` in Lab 02:
1. Click the **More (⋮)** button in the top right of the Cloud Shell toolbar.
2. Click **Download file**.
3. Type the relative path: `terraform-mastery-labs/Terraform Mastery/10_Hands_On_Breakdown_Labs/lab_02_modular_dag_and_graph_visualization/dag_graph.png`.
4. The image downloads directly to your local device for instant viewing!
