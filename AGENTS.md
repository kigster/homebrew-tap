# AGENTS.md

Guidance for AI coding agents working in this Homebrew tap. `CLAUDE.md` is a symlink to this file.

## What this is

`kigster/homebrew-tap` publishes Homebrew formulae for these projects:

| Formula | Project | Kind | Updated by |
| --- | --- | --- | --- |
| `sopsy` | https://github.com/kigster/sopsy | prebuilt binaries | `.github/workflows/update-formula.yml` |
| `svg2og` | https://github.com/kigster/svg2og | prebuilt binaries | `.github/workflows/update-svg2og.yml` |
| `agent-lock` | https://github.com/kigster/agent-lock | Ruby gem | `bin/update-formula` + a manual commit |
| `llm-evals` | https://github.com/kigster/llm-evals | Ruby gem | `bin/update-formula` + a manual commit |
| `dot-agent` | https://github.com/kigster/dot-agent | Ruby gem | `bin/update-formula` + a manual commit |

A new formula gets a row here.

## Every formula update links its release notes

A formula carries no changelog, so the tap's history is where a version links to its notes. Every commit that moves a formula to a new version:

- has the subject `<formula> <version>`, without the `v`, e.g. `sopsy 2.2.0`;
- has a body line `Release notes: https://github.com/kigster/<project>/releases/tag/v<version>`.

```bash
git commit -m "agent-lock 3.1.0" \
  -m "Release notes: https://github.com/kigster/agent-lock/releases/tag/v3.1.0"
```

- The workflows build this message from the release tag; keep them doing so.
- `bin/update-formula <gem> <version>` rebuilds the pinned `resource` blocks too, from the `Gemfile.lock` at the release's tag. Do not edit them by hand.
- Check that the release page exists before committing a manual update. If the project has a tag but no GitHub Release, create the release in that project first (`gh release create v<version> --generate-notes -R kigster/<project>`), with the owner's confirmation.

## Checks

Nothing reaches `main` without passing Homebrew's own checks.

- **`.github/workflows/tests.yml`** runs `brew test-bot` on every pull request and push to `main`:
  - tap syntax (`brew style`, which also runs actionlint on the workflows, `readall` and `audit`), once, on Linux;
  - on a pull request, an install and `brew test` of each changed formula, on `macos-15`, `macos-26` and `ubuntu-latest`.
  - No bottles are uploaded or published.
  - `brew audit` refuses a `sha256` that changes while the URL and version stay the same. The PR label `CI-checksum-change-confirmed` makes `tests.yml` pass `--skip-checksum-only-audit` for that PR only. Only a maintainer adds it, after confirming why the file changed (e.g. a release run rebuilt the assets).
- **`.github/workflows/specs.yml`** runs the specs of `bin/update-formula` (`bundle exec rspec`; coverage must stay above 95%).
- **The updaters** run `generate` → `check` → `push`. `check` runs `brew style`, `brew audit --strict --online`, `brew install` and `brew test` on the generated formula (sopsy on `macos-15`, `macos-26` and Linux; svg2og on both macOS runners); `push` runs only after it passes.
  - The check lives in the updater because a push made with `GITHUB_TOKEN` does not trigger `tests.yml`.
  - `dry_run: true` (manual runs only, default `false`) generates and checks without pushing.

## Releases are owner-gated

The tap is public: a change to `main` reaches every `brew upgrade`.

- **Binary formulae** (`sopsy`, `svg2og`) move on their own. When a `v*` tag is pushed, the project's release workflow dispatches this tap's updater. The owner decides by tagging, so never push a tag the owner does not want on Homebrew while the project holds `TAP_DISPATCH_TOKEN`.
- **Gem formulae** (`agent-lock`, `llm-evals`, `dot-agent`) move only to the version the owner names, and only when they say so. A RubyGems publish does not by itself mean the tap should follow.
- Run an updater workflow by hand only with the owner's yes for that formula and version.
- **Never `gem yank` a version that has been on `main` here**, whether it is a formula's own gem or one of our gems pinned as a `resource`. Formulae download those exact `.gem` files and RubyGems answers 403 for a yanked one, so `brew install` breaks. If a version is bad, publish a fixed one, move the formula to it once the owner names it, and leave the old one up.
