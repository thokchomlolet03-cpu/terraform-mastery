# 12.02 Step-by-Step Firebase Hosting Deployment & CI/CD Guide 🚀🌐

> **"Deploy your interactive Astro textbook to Google's worldwide edge CDN in under 3 minutes with zero cloud bill."**

---

## 1. Prerequisites

1. A free Google account (Gmail / Google Workspace).
2. Node.js (v18+) installed locally.
3. The Astro project at `/Users/lolet/my-tech-blog`.

---

## 2. Local CLI Deployment Protocol

### Step 1: Install the Firebase CLI
```bash
npm install -g firebase-tools
# Verify installation:
firebase --version
```

### Step 2: Authenticate with Google
```bash
firebase login
```
*This opens your browser to securely authorize the Firebase CLI with your Google account.*

### Step 3: Initialize Firebase Hosting
Inside `/Users/lolet/my-tech-blog`:
```bash
firebase init hosting
```
When prompted by the interactive wizard:
1. **Project Selection**: Select `Create a new project` (or select an existing project). Give it a unique ID, e.g. `terraform-mastery-textbook`.
2. **What do you want to use as your public directory?**: Type `dist` (Astro's build output folder).
3. **Configure as a single-page app (rewrite all urls to /index.html)?**: Type `N` (No, Astro is a multi-page static site).
4. **Set up automatic builds and deploys with GitHub?**: Type `Y` (Yes, to create automated GitHub Actions).
5. **File dist/index.html already exists. Overwrite?**: Type `N` (No).

### Step 4: Build & Deploy
```bash
# 1. Build the production static site with Pagefind search index:
npm run build

# 2. Deploy to Google's Global Edge Network:
firebase deploy --only hosting
```

Upon completion, Firebase outputs your live global production URLs:
```text
✔  Deploy complete!

Project Console: https://console.firebase.google.com/project/terraform-mastery-textbook/overview
Hosting URL: https://terraform-mastery-textbook.web.app
```

---

## 3. Automated Zero-Cost GitHub Actions CI/CD

To ensure every `git push` to your repository automatically builds and deploys the textbook:

1. In your GitHub repository settings, add the secret `FIREBASE_SERVICE_ACCOUNT_TERRAFORM_MASTERY_TEXTBOOK` (generated during `firebase init hosting`).
2. The workflow file is located at `.github/workflows/firebase-hosting.yml`:

```yaml
name: Deploy to Firebase Hosting on Push

on:
  push:
    branches:
      - main

jobs:
  build_and_deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Set up Node.js
        uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: "npm"

      - name: Install Dependencies
        run: npm ci

      - name: Build Static Site
        run: npm run build

      - name: Deploy to Firebase Hosting
        uses: FirebaseExtended/action-hosting-deploy@v0
        with:
          repoToken: '${{ secrets.GITHUB_TOKEN }}'
          firebaseServiceAccount: '${{ secrets.FIREBASE_SERVICE_ACCOUNT_TERRAFORM_MASTERY_TEXTBOOK }}'
          channelId: live
          projectId: terraform-mastery-textbook
```

---

## 4. Connecting a Custom Domain for Free

1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Navigate to **Hosting** $\rightarrow$ **Add Custom Domain**.
3. Enter your domain (e.g. `terraform.yourdomain.com`).
4. Add the provided DNS TXT/A records to your domain registrar (e.g. Cloudflare, Namecheap, Route53).
5. Firebase automatically provisions and provisions a free SSL/TLS certificate via Let's Encrypt / Google Trust Services within minutes!
