# Contributing

Thank you for helping improve the toolkit.

## Before opening a change

1. Keep examples fictional. Do not commit a real resume, application, email address, phone number, or private job description.
2. Keep the workflow profession-neutral. A profession-specific example is useful, but shared scripts must not require one profession's section names.
3. Preserve overwrite protection in creation commands.
4. Keep resume output readable as plain text and free of icon fonts.
5. Add or update tests for behavior changes.

Run the full check:

```bash
./tests/run-all.sh
```

Generated applications and PDFs must remain ignored. Review the working tree before submitting:

```bash
git status --short
git ls-files applications outputs '*.pdf'
```

By contributing, you agree that your contribution is licensed under the MIT License.

