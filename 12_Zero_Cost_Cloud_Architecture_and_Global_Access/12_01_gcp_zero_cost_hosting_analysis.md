# 12.01 Cost-bounded static hosting decisions

> “Free tier” is an eligibility rule and quota, not a bill guarantee; choose architecture from current pricing, measured usage, and failure behavior.

## Why this matters

The legacy lesson promised an exact zero bill. That claim ignored external IPv4 charges, traffic spikes, quota cadence, billing eligibility, DNS costs, optional services, taxes, and future price changes. Cost engineering requires a dated estimate and controls, not a slogan.

## Learning outcomes

After this lesson, you should be able to:

- compare GitHub Pages, Firebase Hosting, and Google Cloud load-balanced storage;
- separate fixed, usage-based, and external costs;
- calculate a bounded estimate from current official prices;
- explain quota-exhaustion behavior and billing-plan differences;
- define monitoring and an exit strategy before deployment.

## Analogy: a mobile-data plan

A plan can include an allowance, but the bill depends on eligibility, measured usage, overage behavior, add-ons, and whether service stops or billing begins at the limit.

### Where the analogy breaks

Cloud systems combine many meters and products. A single architecture can incur storage, data transfer, IP, load-balancer, logging, build, DNS, and domain-registration charges under different accounts.

## First-principles reconstruction

### Inputs

- built-site storage size and monthly transfer forecast;
- domain, TLS, preview, CI, and availability requirements;
- current regional prices, quotas, billing plan, and account eligibility;
- failure preference: disable service, alert, cap eligible usage, or pay overage.

### Constraints

Prices and quotas are time-sensitive. A custom domain still has registrar/DNS costs outside hosting. Budget alerts do not stop Compute Engine or persistent-resource charges. Google's 2026 spend-cap preview covers only listed eligible services and explicitly excludes ongoing fixed usage.

### Transformation

For each option, enumerate every billable component, calculate baseline and traffic scenarios, model quota exhaustion, verify in the actual console, and record the evidence date.

### Outputs

A decision record names assumptions, monthly ranges, excluded costs, monitoring, ownership, quota behavior, and the date/source for every price.

## Cost model

```mermaid
flowchart LR
    S["Site bytes"] --> T["Transfer scenarios"]
    R["Requirements"] --> A["Candidate architecture"]
    A --> M["All metered components"]
    T --> M
    M --> E["Dated estimate range"]
    E --> G["Guardrails and monitoring"]
    G --> D["Decision + exit plan"]
```

## Current comparison snapshot

As checked on 2026-08-24:

- Firebase Hosting's Spark pricing table lists 10 GB storage, 360 MB/day transfer, and custom-domain SSL. Its usage guide describes no-cost transfer up to 10 GB/month and says Spark sites are eventually disabled after exceeding the limit. Check the project console because cadence and enforcement matter.
- Google Cloud global forwarding rules list $0.025 per hour for the first five, before data processing and other attached services. That is about `$0.025 × 730 = $18.25` for a 730-hour month, not a universal total.
- GitHub Pages has separate eligibility, limits, and terms; evaluate it from its current official documentation when choosing it.

Firebase Hosting can be a good static-site option, but the correct conclusion is “within the documented no-cost quota under these assumptions,” not “guaranteed $0.00.”

## Safe experiment

1. Build the intended static site and measure `dist/` bytes.
2. Estimate 1,000, 10,000, and 100,000 monthly page views from measured transfer per view.
3. Compare those scenarios against current Firebase Hosting and alternative quotas.
4. Record DNS/domain, CI, and optional-product costs separately.
5. Make no deployment; produce a dated decision record first.

## Failure laboratory

Assume a crawler increases transfer tenfold. Determine whether each platform disables the site, charges overage, or requires a plan change. Add rate, cache, monitoring, and rollback decisions without claiming they eliminate all cost risk.

## Retrieval questions

1. Why is free-tier eligibility not a bill guarantee?
2. Which load-balancer charge creates a fixed baseline in the example?
3. Why does quota cadence matter?
4. Which costs exist outside the hosting platform?
5. What must be dated in a cost decision record?

## Teach-back challenge

Defend one hosting option using measured site size, three traffic scenarios, every billable component, quota-exhaustion behavior, monitoring, and an exit plan.

## Official sources

- [Firebase pricing](https://firebase.google.com/pricing)
- [Firebase Hosting usage, quotas, and pricing](https://firebase.google.com/docs/hosting/usage-quotas-pricing)
- [Google Cloud Load Balancing pricing](https://cloud.google.com/load-balancing/pricing)
- [Google Cloud spend-cap limitations](https://docs.cloud.google.com/billing/docs/how-to/budgets-spend-caps)
- [Terraform plan review](https://developer.hashicorp.com/terraform/cli/commands/plan)

## Friction Hunter storyboard

Create a calculator with site size, views, cache assumptions, plan, and optional services. It shows fixed and variable meters, quota behavior, source date, and uncertainty rather than a single “free” badge.
