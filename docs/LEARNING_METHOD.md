# The Terraform Mastery learning method

This curriculum is designed to produce operational understanding, not command
memorization. Every lesson follows the same six-stage loop.

```mermaid
flowchart LR
    S[Official source] --> A[Analogy]
    A --> F[First principles]
    F --> V[Visual execution model]
    V --> E[Experiment]
    E --> R[Recall and teach-back]
    R --> S
```

## 1. Start from an authoritative source

Use current HashiCorp documentation and the Terraform Core repository as the
source of truth. A lesson may simplify a mechanism, but it must label the
simplification and link to the source that supports the technical claim.

Source priority:

1. Terraform language and CLI documentation.
2. Terraform Core architecture and source code.
3. Official provider documentation in the Terraform Registry.
4. Official HashiCorp tutorials.
5. Clearly labelled supplementary material.

## 2. Build an analogy

The analogy creates a familiar mental handle. It is a bridge, not evidence. Every
lesson includes a section called **Where the analogy breaks** to prevent the model
from becoming a misconception.

## 3. Reconstruct from first principles

Ask four questions:

1. What problem must the system solve?
2. What information must it possess?
3. What constraints must it respect?
4. What observable steps transform input into outcome?

For Terraform, this normally means distinguishing configuration, provider schema,
prior state, refreshed remote-object data, a plan, and an apply operation.

## 4. Draw the execution model

Use Mermaid when sequence, dependency, state transition, or ownership is easier to
understand visually. A diagram must explain one relationship and use terms defined
in the lesson.

## 5. Run a safe experiment

Each lesson ends with a local or explicitly bounded experiment. Prefer built-in,
`local`, `random`, or test-mocked resources before involving a paid cloud API.

Before executing a cloud lab, the learner must know:

- what can be created;
- a dated estimate range and the assumptions that bound it;
- where state is stored;
- how to destroy or recover it.

## 6. Retrieve and teach back

Close the notes and answer the retrieval questions without looking. Then explain
the lesson aloud as if teaching a new engineer. A lesson is complete only when the
learner can predict Terraform's behavior in a new scenario.

## Mastery levels

| Level | Evidence |
| --- | --- |
| Recognize | Define the terms without notes |
| Explain | Teach the mechanism using an analogy and its limits |
| Predict | Read a configuration and predict the plan shape |
| Operate | Complete the experiment and diagnose a failure |
| Design | Choose a safe architecture and defend its tradeoffs |
