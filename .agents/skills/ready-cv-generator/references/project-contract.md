# Project contract

## Canonical paths

- Factual source: `profiles/<profession>/resume.tex`
- Private application: `applications/<profession>/<application-slug>/`
- Shared compiler: `scripts/generate-resume-pdf.sh`
- Shared validator: `scripts/validate-application.sh`
- Local guide: `docs/resume-guide/README.md`
- Strong verbs reference: `docs/STRONG-VERBS_FOR_CV.md`

Never edit a source profile during tailoring. Existing applications are examples only and cannot establish facts absent from the source profile or explicit user confirmation.

## Guide routing

Read on every run:

- `01-intro.md`
- `02-principles-and-format.md`
- `03-experience-structure.md`
- `04-ai-assisted-resume.md`
- `05-experience.md`
- `06-summary.md`
- `13-company.md`
- `14-final-touches.md`
- `16-ats.md`

Read the education, certification, skills, languages, interests, contact, or special-cases chapter when that material is relevant.

## Slug and file rules

Both slugs use lowercase hyphen-case. Append a role slug when the same organization has multiple applications. Never overwrite an existing directory.

Keep the role description in Markdown and preserve the original wording. Keep the source named `resume.tex` and the compiled file named `resume.pdf`.

Escape LaTeX special characters. Use `--` or `\textendash{}` for date ranges. Do not place raw angle brackets in LaTeX text mode. Use plain contact labels and URLs.

## Match report

Include:

1. organization, target title, and source;
2. a short fit assessment;
3. a requirement-to-evidence table with `supported`, `partial`, or `gap`;
4. included and deliberately excluded keywords;
5. material changes from the source profile;
6. compiler, page count, extraction, visual review, and artifact paths.

Keep gaps explicit. Never recommend claiming a missing requirement.

