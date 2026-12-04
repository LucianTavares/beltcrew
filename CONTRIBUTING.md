# Contributing

Thanks for helping. Beltcrew is small on purpose: every rule must earn its place.

By taking part you agree to the [code of conduct](CODE_OF_CONDUCT.md). Security problems are reported privately, as [SECURITY.md](SECURITY.md) explains. Issues and pull requests can be written in English, Portuguese or Spanish.

To propose something, open an issue with the matching template: bug report, new stack profile, or rule proposal.

## Principles
1. **Every rule has a "Why".** Prefer a real incident or a measured problem. A rule without a reason will not be merged.
2. **The core never names a tool.** Stack-specific commands, rules and scenarios go into a profile.
3. **Enforce what must always hold.** If a rule can be checked by a hook or a permission, propose the hook too.
4. **One source per rule.** Docs explain concepts and link to `core/AGENTS.base.md`; they do not restate rules.
5. **Three languages.** Changes to `README*.md` or `docs/` update English, Portuguese and Spanish together. If you cannot translate, say so in the PR and a maintainer will help.

## Adding a profile
See [profiles/README.md](profiles/README.md). Include one real project where you tried it.

## Before opening a pull request
```bash
sh scripts/check.sh
```
It validates JSON, frontmatter, profiles, translations and runs the hook tests. If the change alters behavior, add or update a scenario in `evals/scenarios.md` and describe how you ran it.

Update `CHANGELOG.md` under an "Unreleased" heading.
