# kigster/homebrew-tap

Homebrew formulae for Konstantin's tools.

| Formula | What it is | Kind |
| :-- | :-- | :-- |
| [sopsy](https://github.com/kigster/sopsy) | The missing developer experience for [SOPS](https://github.com/getsops/sops) | Prebuilt binary |
| [svg2og](https://github.com/kigster/svg2og) | Convert Mermaid SVG exports for clean import into OmniGraffle | Prebuilt binary |
| [agent-lock](https://github.com/kigster/agent-lock) | Advisory locks for the coding agents that share one checkout | Ruby gem |
| [llm-evals](https://github.com/kigster/llm-evals) | Run evaluation suites against LLMs, then score and compare the results | Ruby gem |
| [dot-agent](https://github.com/kigster/dot-agent) | Build a machine's coding agents, skills and plugins from your private profile repo | Ruby gem |

## Install

```bash
brew tap kigster/tap

brew install sopsy
brew install svg2og
brew install agent-lock
brew install llm-evals
brew install dot-agent
```

Or without tapping first:

```bash
brew install kigster/tap/sopsy
```

### sopsy

Installs a prebuilt binary, so no Rust toolchain is required, along with the
tools sopsy orchestrates: `sops`, `age`, `ykman`, the YubiKey plugin
`age-plugin-yubikey` and the Secure Enclave plugin `age-plugin-se` (on Linux,
with sopsy newer than 2.3.0).
Homebrew resolves those automatically, so there is no need to run `sopsy deps`
afterward.
`git` is needed too, and comes with Homebrew.

On Linux, YubiKey keys need the `pcscd` service running. `age-plugin-se` is
there so that `sops` can encrypt to a teammate's Secure Enclave key.

On macOS older than 26 (Tahoe), `age-plugin-se` is not installed and Secure
Enclave keys are unavailable; YubiKey, Keychain and portable keys work.

### svg2og

Installs a prebuilt binary, for Apple Silicon and Intel Macs. macOS only.

### agent-lock

Installs the gem and both of its executables, `agent-lock` and the short
`alock`, against Homebrew's own Ruby, with bash and zsh completion for `alock`.
Every runtime dependency in `agent-lock.gemspec`, and theirs, is pinned as a
resource, including the `redis` gem for the Redis backend; no Redis server is
installed, and without one `alock` uses its file store.

> [!NOTE]
> This is why the formula exists. macOS ships Ruby 2.6, the gem needs 3.2 or
> newer, and `gem install` into the system Ruby wants `sudo`. Homebrew's Ruby
> is neither of those problems.

### llm-evals

Installs the gem and both of its executables, `llm-evals` and the short
`evals`, against Homebrew's own Ruby (the gem needs 3.4 or newer), with bash
and zsh completion for `evals`.

Every runtime dependency in `llm-evals.gemspec`, and theirs, is pinned as a
resource. None of the gems the repository's Gemfile adds for development and
tests are included.

### dot-agent

Installs the gem and both of its executables, `dota` and `pr-review-labels`,
against Homebrew's own Ruby (the gem needs 4.0 or newer), with bash and zsh
completion for `dota`.

It also installs `gh`, which `dota` runs, and `bash`, `jq` and `just`, which the
skills it ships use. Leave any of the last three out with, for example,
`brew install dot-agent --without-just`. `dota` runs `git` too, which comes with
Homebrew. On Linux, opening the PDF or the diagram page needs `xdg-open`, from
your distribution's `xdg-utils`.

Every runtime dependency in `dot-agent.gemspec`, and theirs, is pinned as a
resource, at the versions in that release's `Gemfile.lock`. So is `rugged`,
which `dota` would otherwise install on first use; it is compiled with `cmake`
and `pkgconf`, which are build dependencies.

`dota install` runs the installers your profile lists, `gem install` among
them. They see your own gem environment, not the formula's, so those gems go
where your shell's `gem` puts them.

## How formulae stay up to date

**The binaries.** Releases of sopsy (macOS and Linux) and svg2og (macOS)
publish prebuilt assets, and a GitHub Actions workflow refreshes the version
and the per-platform `sha256` when one lands. The workflow pushes the new
formula to `main` only after `brew style`, `brew audit --strict --online`,
`brew install` and `brew test` pass on it, on every platform it supports.

**The gems.** A gem has no release assets to watch, so `bin/update-formula`
does the same job in one command. It moves the gem, and rebuilds the pinned
dependencies from the `Gemfile.lock` at the release's `v<version>` tag, with the
checksums RubyGems publishes. It stops, and writes nothing, when a checksum
differs from the locked one.

```bash
gem push pkg/agent-lock-3.1.0.gem      # in the gem's repository, tag pushed too
bin/update-formula -n agent-lock 3.1.0 # here: say what would change
bin/update-formula agent-lock 3.1.0
git commit -am "agent-lock 3.1.0" \
  -m "Release notes: https://github.com/kigster/agent-lock/releases/tag/v3.1.0"
```

Every formula update commit links the release notes this way; the two
workflows above do it for the binaries. See `AGENTS.md`.

There is no `version` line in a gem formula. Homebrew reads it out of the URL,
and stating it twice is something `brew audit` objects to.

**Every change.** Pull requests and pushes to `main` run `brew test-bot`:
`brew style`, `readall` and `audit` over the whole tap, and on a pull request
an install and `brew test` of each changed formula on macOS and Linux. The
specs of `bin/update-formula` run as well.

## License

MIT, matching each of the tools.
