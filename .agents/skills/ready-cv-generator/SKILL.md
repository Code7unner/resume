---
name: ready-cv-generator
description: Generate a truthful, role-tailored resume and submission-ready PDF for any profession from a local source profile and a job description.
---

# Ready CV Generator

Produce a complete application from a profession profile. Finish with a compiled, text-extractable PDF and a factual match report.

## Required inputs

Require a profession slug and a full job description or vacancy URL. Derive an application slug from the organization and role when possible. Ask only when ambiguity would change the profile or destination.

Read [references/project-contract.md](references/project-contract.md) before editing files.

## Workflow

1. Read `profiles/<profession>/resume.tex` as the sole factual source.
2. Save the supplied role verbatim as `applications/<profession>/<application-slug>/description.md`. When the input is a URL, retrieve the current page and record the URL and access date.
3. Read the mandatory local guide chapters listed in the project contract. Use the conditional chapters when relevant.
4. Group requirements into explicit must-haves, repeated responsibilities or domain terms, and optional qualifications.
5. Map each requirement to source-profile evidence. Mark it `supported`, `partial`, or `gap`. Never turn adjacent experience into claimed experience.
6. Run `scripts/new-application.sh <profession> <application-slug> <description.md>`. Never modify the source profile while tailoring an application.
7. Tailor the copied `resume.tex` by selecting, ordering, and clarifying supported facts.
8. Write `match-report.md` with the target, evidence map, keyword choices, deliberate omissions, factual gaps, and validation results.
9. Run `scripts/validate-application.sh applications/<profession>/<application-slug>`. Fix every compilation, overflow, placeholder, page-count, or extraction failure.
10. Render the PDF to images with `pdftoppm` and inspect every page for clipping, crowding, poor breaks, or excessive empty space.
11. Re-run validation and return paths to all four application artifacts.

## Content rules

- Preserve names, employers, dates, education, metrics, tools, and scope unless the source profile supports a change.
- Do not invent metrics, projects, certifications, leadership scope, work authorization, location flexibility, or proficiency.
- Target one role. Remove or compress irrelevant material instead of adding generic claims.
- Use the vacancy's exact terminology only when the candidate can substantiate it.
- Keep a summary to roughly three or four lines.
- Order relevant skills and competencies by importance to the role.
- Keep reverse chronology and put the strongest relevant bullets first.
- Prefer strong verb, concrete work, and verified result or scope.
- Use concise natural English without first-person pronouns, keyword stuffing, or promotional filler.
- Avoid em dashes in resume prose.

## Layout and ATS rules

- Produce a text-based PDF of one or two pages with a single reading order.
- Require a summary, experience, education, and a profession-relevant skills or competencies section.
- Accept headings such as `Professional Summary`, `Executive Summary`, `Professional Experience`, `Leadership Experience`, `Technical Skills`, `Design Skills`, and `Core Competencies`.
- Keep contact information in the document body.
- Do not add photos, skill bars, layout tables, hidden keywords, icon fonts, or `\fa...` commands.
- Keep fonts, dates, spacing, punctuation, and bullets consistent.
- Verify extracted text with `pdftotext`.

## Output contract

```text
applications/<profession>/<application-slug>/
├── description.md
├── match-report.md
├── resume.tex
└── resume.pdf
```

Never overwrite an existing application. Do not create a cover letter or interview guide unless requested.

