# Friction Hunter Publication Contract

Terraform Mastery is the source curriculum. Friction Hunter is the publication
surface. Do not maintain two independent copies of the same lesson.

## Implemented publication pipeline

- Canonical repository: <https://github.com/thokchomlolet03-cpu/terraform-mastery>
- Website repository: <https://github.com/thokchomlolet03-cpu/my-tech-blog>
- The website pins this repository under `curriculum/terraform-mastery` as a Git
  submodule.
- `scripts/sync-terraform-curriculum.mjs` deterministically generates the 12
  stable Astro module pages from the reviewed lesson files and lab guides.
- Generated pages record the source commit, source paths, and a SHA-256 content
  checksum. CI runs the generator in check mode and fails when publication has
  drifted from the pinned curriculum revision.

To publish a curriculum update:

1. update and verify this repository;
2. push the reviewed commit;
3. update the website submodule to that commit;
4. run `pnpm run sync:curriculum` in the website repository;
5. commit the submodule pointer and generated articles together;
6. let CI validate and deploy the static site.

## Content flow

```mermaid
flowchart LR
    S["Official source"] --> C["Terraform Mastery lesson"]
    C --> V["Curriculum validation"]
    V --> A["Friction Hunter article"]
    A --> Q["Published-page QA"]
```

The repository lesson remains the technical source of truth. A website article
may shorten the lesson, improve the narrative, or add an animation, but it must
link to the source lesson and preserve its technical boundaries.

## Recommended article metadata

```yaml
title: "Automation as Repeatable Execution"
description: "A first-principles model of automation before Terraform syntax"
series: "terraform-mastery"
module: 1
lesson: 1
level: "foundation"
status: "reviewed"
source_repository: "terraform-mastery"
source_path: "01_Foundations_The_Physical_and_OS_Reality/01_01_automation_first_principles.md"
official_sources:
  - "https://developer.hashicorp.com/terraform/intro"
```

Adapt the field names to the Astro content collection schema rather than creating
a second schema. Use ordinary Markdown for static lessons and MDX/Astro components
only when the interaction adds learning value.

## Visual rules

- Use Mermaid for architecture, dependency, state, and sequence diagrams.
- Use animation only for change over time: refresh → plan → approval → apply, graph
  scheduling, state locking, replacement order, or failure recovery.
- Always provide a static explanation and reduced-motion behavior.
- Place a prediction prompt before an animation so the learner must commit to an
  answer before seeing the result.

## Publication gate

An article is publishable only when:

- its source lesson is marked **Rewritten** in `REWRITE_STATUS.md`;
- each important claim has an official source;
- commands are non-destructive by default and state prerequisites and cleanup;
- the analogy includes a “where it breaks” boundary;
- the diagram matches the prose and has text equivalents;
- mobile layout, code overflow, links, and reduced motion are checked;
- the deployed URL is opened and verified after publication.

## Initial article series

1. Automation as repeatable execution
2. From Terraform configuration to a cloud API
3. Choosing the right automation boundary

These three Module 01 lessons form a coherent introductory Friction Hunter series
and are the first content approved for adaptation.
