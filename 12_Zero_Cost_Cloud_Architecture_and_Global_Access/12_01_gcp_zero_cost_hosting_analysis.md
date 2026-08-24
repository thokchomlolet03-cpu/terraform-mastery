# 12.01 GCP Zero-Cost ($0.00/Month) Architectural & Financial Breakdown 💰☁️

> **"A senior cloud architect designs not only for scale and resilience, but for ruthless financial efficiency. Understanding the exact billing boundaries between GCP services separates true engineers from expensive operators."**

---

## 1. The Core Problem: The Hidden $18/Month GCP Static Hosting Trap

Many engineers make a costly mistake when attempting to host a static website on Google Cloud Platform:

```
[Common Mistake Pipeline]
Astro Static Site (dist/) 
   ──► Upload to GCS Bucket ($0.00 - Free Tier Storage)
   ──► Attach Custom Domain with HTTPS Certificate
   ──► REQUIRES: Google Cloud Global External HTTP(S) Load Balancer (Classic or Modern)
   ──► MINIMUM BILL: ~$18.25 / month (Forwarding Rule + Google Frontend Base Charge)
```

### Why GCS + Custom Domain Incurs Costs
1. **Google Cloud Storage (GCS)** supports custom domain CNAME routing over unencrypted HTTP (`http://c.storage.googleapis.com`), but **cannot terminate custom SSL/TLS certificates natively**.
2. To enable HTTPS (`https://yourdomain.com`), GCP requires a **Global External Application Load Balancer** with a backend bucket and Google-managed SSL certificate.
3. GCP charges **$0.025 per hour for the first 5 forwarding rules**, resulting in:
   $$\$0.025 \times 24 \text{ hours} \times 30.4 \text{ days} \approx \$18.25 \text{ / month}$$
   This charge occurs even if your website receives **zero visits**.

---

## 2. The Solution: The $0.00 Firebase Hosting on GCP Architecture

Instead of raw GCS + Load Balancer, we leverage **Firebase Hosting (Spark Plan)**:

```mermaid
flowchart TD
    subgraph Google Cloud Global Edge Network
        FirebaseCDN["Google Edge CDN (SSD Cached Worldwide)"]
        AutoSSL["Google-Managed SSL/TLS (Auto-Renewing, $0.00)"]
    end

    subgraph User Interaction
        Browser["Web Browser Anywhere<br/>(Laptop / Tablet / Phone)"]
    end

    subgraph Textbook Delivery
        AstroBuild["Astro Static HTML/CSS/JS (dist/)"]
    end

    AstroBuild -->|firebase deploy| FirebaseCDN
    FirebaseCDN <--> AutoSSL
    Browser <-->|HTTPS (Zero Latency Edge)| FirebaseCDN
```

### Firebase Hosting Free Tier (Spark Plan) Quotas:
| Metric | Firebase Spark Plan Quota | Typical Astro Site Usage | Cost |
| :--- | :--- | :--- | :--- |
| **Storage** | 10 GB | ~25 MB | **$0.00** |
| **Data Transfer (Egress)** | 10 GB / month (360 MB/day) | ~500 MB / month | **$0.00** |
| **Custom Domains** | Unlimited with Free SSL | 1 Domain | **$0.00** |
| **Global CDN Caching** | Included at all Google Edges | Included | **$0.00** |
| **Fixed Hourly Fee** | **$0.00** (No Load Balancer required) | $0.00 | **$0.00** |

---

## 3. The Access-Anywhere Execution Engine: Google Cloud Shell

Static web hosting cannot run bash test harnesses (`verify.sh`) or compile Go provider plugins. Provisioning a dedicated Compute Engine VM (e.g. `e2-standard-4`) would cost $50–$150/month.

Instead, we use **Google Cloud Shell** (`shell.cloud.google.com`):

```
┌────────────────────────────────────────────────────────────────────────┐
│                        Google Cloud Shell                              │
│  - Ephemeral Debian Linux Container                                   │
│  - 5 GB Persistent Home Directory (/home/username)                    │
│  - Pre-installed: terraform, git, go, docker, gcloud                   │
│  - Cost: EXACTLY $0.00 / month                                         │
│  - Accessible via any web browser across the globe                     │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Cost Comparison Matrix

| Component | Traditional GCP Deployment | The Optimized Zero-Cost Architecture | Monthly Savings |
| :--- | :--- | :--- | :--- |
| **Static Web Hosting** | GCS Bucket + Global Load Balancer | **Firebase Hosting (Spark)** | **-$18.25** |
| **SSL/TLS Certificate** | Commercial SSL or GLB Cert Fee | **Firebase Auto-SSL** | **$0.00** |
| **Lab Execution VM** | Compute Engine `e2-medium` ($25/mo) | **Google Cloud Shell** | **-$25.00** |
| **Cloud Provider Calls** | Provisioning Paid EC2/GCE Instances | **Mock Providers (`local`/`random`/Go)** | **-$10.00** |
| **TOTAL MONTHLY BILL** | **~$53.25 / month** | **$0.00 / month** | **100% Free** |
