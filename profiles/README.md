# Profiles

A profile tells Beltcrew how a stack fills in the core's command roles ("test", "validate", "run in a real environment") and what extra rules and scenarios it needs. The core never names a tool; profiles do.

`/beltcrew:init` detects the stack, proposes one or more profiles, and merges them: a profile's `extends` are applied first, then the profile itself overrides them. A monorepo can use several profiles, each scoped to its folder through `area_rules` paths.

## Fields

| Field | Meaning |
| --- | --- |
| `id`, `name` | Identifier and display name |
| `extends` | Profiles merged before this one |
| `detect` | Hints `/beltcrew:init` looks for (files, or `file:text` meaning the file contains the text) |
| `commands` | `test`, `typecheck`, `lint`, `architecture`, `validate` run without approval (`architecture` checks dependency direction between layers and is set only when the project already has the tool); `build_real`, `audit` always need approval. `validate` must be what the pre-push hook runs |
| `real_env` | Where real-environment proof happens |
| `platforms` | Platforms and versions to cover in scenarios |
| `release` | `artifact`, `version_file`, `unique_build_code` (adds the version codes table), `store_notes_limit` |
| `scenarios_extra` | Scenarios added to every block |
| `area_rules` | Core area rules to install (`ui`, `backend`) with their `paths` globs |
| `ui` | `native_dialogs` to avoid and the project's `dialog_component` |
| `rules` | Profile rule files in `rules/`, installed to `.claude/rules/` |
| `docs` | Versioned documentation links (`<version>` is filled from the lockfile) |
| `max_files_per_delivery` | Size guide for one delivery |

Values in `<angle brackets>` are asked of the user or read from the project during init.

## Contributing a profile
Copy `generic/profile.yaml`, fill it in for your stack, add rule files only for what the core does not cover, and open a pull request with one real project where you tried it.
