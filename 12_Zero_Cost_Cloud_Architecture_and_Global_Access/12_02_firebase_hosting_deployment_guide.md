# 12.02 Governed Firebase Hosting deployment

> A safe static-site release binds a reviewed source revision to a reproducible build, preview evidence, least-privilege deployment identity, and observable rollback.

## Why this matters

Hosting is only the final step. A deployment can publish stale content, expose secrets, overwrite routing, exceed quota, or make a broken build live. Manual CLI use is useful for first setup; production publishing needs protected configuration and evidence.

## Learning outcomes

After this lesson, you should be able to:

- distinguish Firebase Hosting from Firebase App Hosting;
- configure an Astro static build directory correctly;
- test locally and use preview channels before live release;
- establish CI using Firebase's supported GitHub integration;
- verify domain, certificate, quota, and rollback state.

## Analogy: publishing a new book edition

The source revision is the manuscript, the build is typesetting, a preview is the proof copy, and live deployment is distribution. You keep the prior edition so a defective release can be withdrawn.

### Where the analogy breaks

A web deployment changes globally cached content and routing. DNS and certificate provisioning are asynchronous, previews have expiration, and usage quotas continue after publication.

## First-principles reconstruction

### Inputs

- immutable website source and lock file;
- known Node/package-manager versions and Astro build command;
- Firebase project/site identity and `firebase.json`;
- deployment identity, protected branch, quota plan, and domain ownership.

### Constraints

Firebase Hosting serves static assets; adding Functions, Cloud Run, or App Hosting introduces other products and pricing. Spark quota exhaustion can disable the site. Custom-domain certificate provisioning can take time and DNS ownership must be proven.

### Transformation

Install dependencies from the lock file, run quality gates, build `dist/`, serve or emulate locally, deploy a preview, approve the exact revision, then deploy only Hosting to the live channel.

### Outputs

Evidence includes source SHA, dependency/runtime versions, build result, preview URL, approval, live release ID/URL, domain certificate status, usage baseline, and rollback target.

## Release model

```mermaid
sequenceDiagram
    participant V as Protected VCS
    participant C as CI
    participant P as Preview channel
    participant G as Approval gate
    participant L as Live Hosting
    V->>C: Immutable revision
    C->>C: Install, test, build dist
    C->>P: Preview deploy
    P-->>G: URL + evidence
    G-->>C: Approve revision
    C->>L: Deploy Hosting only
    L-->>V: Release result + URL
```

## First deployment

From the actual Astro project root—not this curriculum repository:

```bash
corepack enable
pnpm install --frozen-lockfile
pnpm run build
npx firebase-tools login
npx firebase-tools init hosting
npx firebase-tools emulators:start --only hosting
npx firebase-tools deploy --only hosting
```

Choose `dist` as the public directory. For a normal statically generated multi-page Astro site, do not configure a blanket single-page rewrite unless the application truly needs it. Review generated `firebase.json` and `.firebaserc` before commit.

For GitHub, use the current Firebase CLI workflow (`firebase init hosting:github`) and inspect every generated permission, secret, action reference, preview trigger, and live branch. Protect the live environment and avoid exposing deployment credentials to untrusted fork code. In higher-assurance environments, evaluate short-lived federation rather than long-lived service-account keys.

## Safe experiment

1. Build the site and serve `dist/` locally.
2. Check root, article, asset, 404, canonical URL, RSS, and search behavior.
3. Initialize Hosting in a disposable Firebase project or carefully review with `--debug` only when authorized.
4. Deploy a preview channel before live.
5. Verify release history, then delete the preview and project if it was disposable.

## Failure laboratory

Configure an incorrect public directory in a disposable setup. Observe the preview, correct it, and document which build assertion should prevent an empty or stale directory from reaching live.

## Retrieval questions

1. Why is `dist` the usual Astro Hosting directory?
2. When is a single-page rewrite inappropriate?
3. What should a preview prove?
4. Which revision does approval authorize?
5. What changes when dynamic services are added?

## Teach-back prompt

Explain a Firebase release from source to rollback, including build reproducibility, preview, identity, protected live deploy, custom-domain provisioning, quota monitoring, and evidence.

## Official sources

- [Firebase Hosting quickstart](https://firebase.google.com/docs/hosting/quickstart)
- [Test, preview, and deploy](https://firebase.google.com/docs/hosting/test-preview-deploy)
- [Connect a custom domain](https://firebase.google.com/docs/hosting/custom-domain)
- [Hosting usage and pricing](https://firebase.google.com/docs/hosting/usage-quotas-pricing)
- [Terraform's core review workflow](https://developer.hashicorp.com/terraform/intro/core-workflow)

## Website storyboard

Show a release conveyor from commit through build, local checks, preview, approval, live, domain TLS, monitoring, and rollback. Learners must attach evidence before each gate opens.
