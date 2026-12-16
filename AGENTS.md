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
- Check that the release page exists before committing a manual update. If the project has a tag but no GitHub Release, create the release in that project first (`gh release create v<version> --generate-notes -R kigster/<project>`), with the owner's confirmation.

## Releases are owner-gated

The tap is public: a change to `main` reaches every `brew upgrade`.

- **Binary formulae** (`sopsy`, `svg2og`) move on their own. When a `v*` tag is pushed, the project's release workflow dispatches this tap's updater. The owner decides by tagging, so never push a tag the owner does not want on Homebrew while the project holds `TAP_DISPATCH_TOKEN`.
- **Gem formulae** (`agent-lock`, `llm-evals`) move only to the version the owner names, and only when they say so. A RubyGems publish does not by itself mean the tap should follow.
- Run an updater workflow by hand only with the owner's yes for that formula and version.
