# 09.03 Associate 004 practice and error review

> Practice is useful only when every answer is mapped to an objective and every error changes the learner's mental model.

## Why this matters

Large banks of untraceable questions reward pattern matching. A smaller balanced set with contrastive explanations exposes whether you understand Terraform's workflow, configuration, modules, state, maintenance, and HCP Terraform boundaries.

## Learning outcomes

After this lesson, you should be able to:

- answer all three published Associate question formats;
- justify answers using a specific official objective;
- identify why distractors are wrong;
- classify errors by misconception rather than score alone;
- turn weak areas into safe experiments and retrieval cards.

## Analogy: reviewing a chess game

The final score says who won; analysis explains which decisions were flawed and what pattern should be recognized next time.

### Where the analogy breaks

Terraform questions have documented product semantics rather than an adversary. The objective is reliable recall of current behavior, not outsmarting trick questions; HashiCorp explicitly says its questions are not intended as tricks.

## First-principles classification

### Inputs

- an objective-tagged prompt with one unambiguous best answer;
- current official documentation;
- the learner's answer, confidence, and explanation.

### Constraints

Question formats are true/false, multiple choice, and multiple answer. Avoid provider-specific facts outside the blueprint, undocumented internals, invented weights, and claims whose truth depends on missing context.

### Transformation

Answer without notes, state confidence, explain the governing rule, inspect each distractor, verify against the linked objective, and record the misconception if wrong.

### Outputs

An error log groups misses as scope, phase, precedence, state-versus-remote, module scope, command semantics, or HCP Terraform boundary.

## Review loop

```mermaid
flowchart LR
    Q["Objective-tagged question"] --> A["Answer + confidence"]
    A --> J["Justify rule"]
    J --> V["Verify officially"]
    V --> W{"Correct?"}
    W -->|No| M["Record misconception"]
    M --> X["Run safe experiment"]
    X --> Q
    W -->|Yes| R["Schedule retrieval"]
```

## Practice set

Answer before expanding the explanation.

1. **True/false — 1b:** Declarative IaC makes infrastructure changes automatically correct.
   **False.** It makes desired configuration reviewable and repeatable; an incorrect declaration can still cause harmful changes.

2. **Multiple choice — 2a:** Which command installs required providers and updates dependency selections for a new working directory?
   A. `terraform validate` B. `terraform init` C. `terraform show` D. `terraform output`
   **B.** Init prepares the working directory and installs selected dependencies.

3. **Multiple answer — 3:** Which two commands normally create an execution plan as part of their behavior? Choose two.
   A. `terraform plan` B. `terraform fmt` C. `terraform apply` without a saved plan D. `terraform state list`
   **A and C.** Apply in automatic plan mode creates a plan before approval/execution.

4. **Multiple choice — 4a:** Which block reads existing information without declaring Terraform ownership of that object?
   A. `resource` B. `data` C. `output` D. `terraform`
   **B.** A data source reads data; a managed resource declares lifecycle ownership.

5. **True/false — 4b:** A reference from one resource argument to another resource attribute can create an implicit dependency edge.
   **True.** Terraform derives graph relationships from expression references.

6. **Multiple choice — 4g:** Which construct validates a rule about an input variable at its declaration?
   A. `validation` B. `backend` C. `provider` D. `moved`
   **A.** A variable `validation` block rejects values that fail its condition.

7. **Multiple choice — 5b:** Can a child module directly access an arbitrary variable declared only in its parent?
   A. Yes B. No; the caller must pass a value through a module input
   **B.** Module input/output interfaces establish scope and data flow.

8. **Multiple answer — 5d:** Which two are valid ways to control module code selection? Choose two.
   A. Registry module `version` constraint B. Git source immutable `ref` C. Editing `.terraform.lock.hcl` to add a module D. Provider `alias`
   **A and B.** The dependency lock file tracks providers, not remote module versions.

9. **True/false — 6b:** Every Terraform backend supports state locking.
   **False.** Locking behavior depends on backend support and configuration.

10. **Multiple choice — 6d:** What does `terraform plan -refresh-only` primarily propose?
    A. Recreate drifted objects B. Update state/output values to observed remote changes C. Skip refresh D. Delete state
    **B.** Refresh-only changes Terraform's recorded view, subject to review/apply.

11. **Multiple choice — 7a:** Which configuration block can declare an import so the operation is reviewable in a plan?
    A. `import` B. `moved` C. `check` D. `locals`
    **A.** Import blocks support configuration-driven import.

12. **Multiple answer — 7b/7c:** Which two help inspect or troubleshoot without directly editing raw state? Choose two.
    A. `terraform state list` B. `TF_LOG` C. Editing `terraform.tfstate` D. Deleting `.terraform` during apply
    **A and B.** Use supported CLI inspection and controlled logging.

13. **Multiple choice — 8c:** In HCP Terraform, what groups related workspaces for organization and access patterns?
    A. Project B. Provider alias C. Local value D. Resource instance
    **A.** Projects organize workspaces; confirm current feature details in HCP Terraform docs.

14. **True/false — 8b:** A policy failure can never block an HCP Terraform run.
    **False.** Depending on framework and enforcement level, policy failures can prevent a run from proceeding.

15. **Multiple choice — 8d:** Which command authenticates the Terraform CLI to HCP Terraform?
    A. `terraform login` B. `terraform fmt` C. `terraform graph` D. `terraform force-unlock`
    **A.** Login obtains/stores an API token through the supported CLI workflow.

## Safe experiment

1. Answer all questions without notes and record confidence from 1–3.
2. For every wrong or low-confidence answer, map the question to the official sub-objective.
3. Verify it using the content list's linked source.
4. Run one local experiment for a workflow/state misconception.
5. Re-answer only missed questions after a delay.

## Failure laboratory

Rewrite one question so two answers become conditionally correct. Identify the missing context, then repair the prompt until it has one defensible answer or an explicit number of selections.

## Retrieval questions

1. Which three question formats are published?
2. Why should every question have an objective tag?
3. What does confidence reveal beyond correctness?
4. How should a wrong answer change later study?
5. Which kinds of facts should be excluded from this question bank?

## Teach-back challenge

Choose three missed questions and teach the governing rule, why every distractor fails, how you verified it, and which safe experiment would expose the same misconception.

## Official sources

- [Official Associate 004 content list](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-review-004)
- [Official Associate 004 sample questions](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-questions-004)
- [Core Terraform workflow](https://developer.hashicorp.com/terraform/intro/core-workflow)
- [HCP Terraform overview](https://developer.hashicorp.com/terraform/cloud-docs/overview)

## Website storyboard

Build an objective-tagged quiz that records answer, confidence, explanation, and misconception. The dashboard shows error categories and schedules only weak concepts for retrieval.
