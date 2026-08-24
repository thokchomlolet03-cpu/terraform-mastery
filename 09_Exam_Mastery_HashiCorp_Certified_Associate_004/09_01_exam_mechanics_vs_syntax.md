# 09.01 Associate 004 blueprint and evidence-based preparation

> Prepare against HashiCorp's published objectives, not invented weightings or collections of obscure trivia.

## Why this matters

Certification study becomes disorganized when every interesting Terraform detail is treated as examinable. The official Associate 004 content list is the scope contract. It currently names eight domains and maps each sub-objective to official documentation and tutorials.

## Learning outcomes

After this lesson, you should be able to:

- name the eight official Associate 004 domains;
- turn each sub-objective into observable evidence;
- distinguish Associate scope from advanced production and provider-development topics;
- use recall, prediction, execution, and correction as a study loop;
- verify current exam information before booking or sitting the exam.

## Analogy: a flight syllabus

A pilot trains against a published syllabus. Weather theory may be broad, but the syllabus defines the maneuvers that must be demonstrated. A training log reveals gaps better than rereading the manual.

### Where the analogy breaks

The Associate exam uses true/false, multiple-choice, and multiple-answer questions rather than a live Terraform flight test. Hands-on practice remains useful because it makes conceptual answers retrievable and correct.

## First-principles classification

### Inputs

- the current official Associate 004 content list;
- official documentation/tutorials mapped to each sub-objective;
- a local disposable Terraform environment;
- a record of attempted questions and error explanations.

### Constraints

HashiCorp can update certification pages, product behavior, and HCP Terraform features. The official content list does not publish the percentage weights shown in the legacy version of this module. Provider-specific expertise is not required by the published blueprint.

### Transformation

For each sub-objective: explain it from memory, predict a command or configuration result, verify safely, explain mistakes, and schedule retrieval. Mark mastery only when you can distinguish a correct answer from plausible alternatives.

### Outputs

A coverage matrix connects every official sub-objective to one explanation, one safe exercise, one correct result, and one reviewed error or edge case.

## Official objective map

1. Infrastructure as Code with Terraform
2. Terraform fundamentals
3. Core Terraform workflow
4. Terraform configuration
5. Terraform modules
6. Terraform state management
7. Maintain infrastructure with Terraform
8. HCP Terraform

Do not assign unofficial percentages. Use the official page's lettered sub-objectives—such as 3b `init`, 4g custom conditions, 6d drift/state, and 8d HCP Terraform integration—as the checklist.

## Study loop

```mermaid
flowchart LR
    O["Official sub-objective"] --> R["Recall without notes"]
    R --> P["Predict an outcome"]
    P --> E["Execute safe example"]
    E --> X{"Prediction correct?"}
    X -->|No| C["Explain and classify error"]
    X -->|Yes| Q["Answer contrast question"]
    C --> R
    Q --> S["Schedule retrieval"]
```

## Worked example

For 6b, “Describe state locking”:

- Recall: locking prevents concurrent supported operations from writing the same state when the backend supports it.
- Predict: a second local apply with a short timeout should fail while the first holds the lock.
- Execute: use Lab 03's local-only contention harness.
- Contrast: locking is not state storage, versioning, or resource-level cloud locking.
- Evidence: retain the observed lock diagnostic and a one-sentence correction.

## Safe experiment

1. Copy all official sub-objectives into a personal coverage table.
2. Link Modules 01–08 to each objective they actually cover.
3. Choose one weak objective and complete recall/predict/execute/explain.
4. Answer the official sample questions without notes.
5. Revisit errors after one day and one week.

## Failure laboratory

Take one advanced topic—such as writing a provider or choosing Terragrunt—and try to map it to an Associate 004 sub-objective. If it does not map directly, label it enrichment rather than letting it displace exam preparation.

## Retrieval questions

1. How many domains are in the official 004 content list?
2. Where should scope questions be resolved?
3. Does the official content list publish domain percentages?
4. Which question formats do the official samples demonstrate?
5. What evidence marks one sub-objective as mastered?

## Teach-back prompt

Explain your preparation system to another candidate and demonstrate how every study activity maps to a published 004 sub-objective and produces retrievable evidence.

## Official sources

- [Associate 004 preparation collection](https://developer.hashicorp.com/terraform/tutorials/certification-004)
- [Official Associate 004 content list](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-review-004)
- [Official Associate 004 learning path](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-study-004)
- [Official sample questions](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-questions-004)

## Website storyboard

Render the eight domains as a coverage map. Each sub-objective opens its explanation, experiment, retrieval card, confidence, and next-review date; enrichment topics appear separately.
