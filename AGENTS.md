# Repository guidance

- This is currently a minimal source/resources repository for the Padimai On-chain Artist residency; the tracked project content is `README.md` plus the GPLv3 `LICENSE`.
- There is no application/package manifest, dependency lockfile, build system, test suite, formatter/linter configuration, code generation, or CI workflow in the repository. Do not assume an install or verification command; inspect newly added project files for their own instructions.
- Keep generated files, local environments, and build artifacts out of commits; the root `.gitignore` contains the repository’s current ignore policy.
- Preserve the licensing terms in `LICENSE` when adding or modifying distributable source or resources.
