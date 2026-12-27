# Changelog

Every change to the catalog that a project using its plugins or components can notice is written down here, newest first.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). A release tag `vX.Y.Z` covers the whole catalog, and `v0.Y` moves to the latest release of each minor version, which may change what a package takes and does; a release candidate `vX.Y.Z-rc.N` is a pre-release of `[Unreleased]`, which `v0.Y` names only before the first release of its minor version; a tag `<name>-vX.Y.Z` only names the release assets of a compiled plugin. A release that needs a later OpsTruss or a later version of a tool says so first, under Upgrade notes.

## [Unreleased]

## [0.1.0] - 2026-12-27

### Upgrade notes

- The catalog continues at 0.x with OpsTruss: write `github.com/opstruss/catalog@v0.1` in `uses:` for `@v1`, which stays at `v1.0.0` for OpsTruss 1.0.0. `v0.1` moves only to fixes and additions; a release that changes what a package takes or does is the next minor version, which a project names itself.
- It needs OpsTruss 0.1 or later. OpsTruss 1.0.0 takes the level `0.1` of these packages for an older one, so it does not say that it is too old.
- Each unit that uses a package of the catalog runs once more after the move, since the manifest of every package changed and with it the hash of the package.

### Added

- [s3](plugins/s3): a backend that keeps the state of OpsTruss in a bucket of Amazon S3, or of a storage that speaks S3 with conditional writes and deletes, so a team and CI share the records and locks of a stack, and a plan reads a stack with one `aws`; needs `aws` 2.32.33 and `jq` 1.6.

### Fixed

- [terraform](plugins/terraform) and [tofu](plugins/tofu) now show imports in the plan and run `up` even when the imported resource already matches the module.

## [1.0.0] - 2026-11-18

The first release of the catalog: 11 plugins and 1 component for OpsTruss 1.0. Each package names the oldest OpsTruss and tool versions that it takes, and stops with the version that it needs when one is older. Its README says what it does.

### Added

| Package | Kind | Units of | Needs, at least |
|---|---|---|---|
| [tofu](plugins/tofu) | plugin | OpenTofu root modules | `tofu` 1.6, `jq` 1.6 |
| [terraform](plugins/terraform) | plugin | Terraform root modules | `terraform` 1.5, `jq` 1.6 |
| [compose](plugins/compose) | plugin | Docker Compose projects | `docker` with Compose 2.23, `jq` 1.6 |
| [brew](plugins/brew) | plugin | Homebrew formulae and casks | `brew`, `jq` 1.6 |
| [apt](plugins/apt) | plugin | Debian and Ubuntu packages, as root | `apt-get`, `dpkg-query`, `jq` 1.6, `sudo` |
| [dnf](plugins/dnf) | plugin | Fedora, RHEL, and other RPM packages, as root | `dnf`, `rpm`, `jq` 1.6, `sudo` |
| [restic](plugins/restic) | plugin | restic repositories, with tasks to back up, forget, check, and restore | `restic` 0.17.1, `jq` 1.6 |
| [vault](plugins/vault) | plugin | none: its task `read` gives secrets of Vault | `vault` 1.10, `jq` 1.6 |
| [ansible](plugins/ansible) | plugin | Ansible playbooks | `ansible-playbook` and `ansible-config` of ansible-core 2.16, `jq` 1.6 |
| [mise](plugins/mise) | plugin | The tools of mise configurations | `mise` 2025.11, `jq` 1.6 |
| [chezmoi](plugins/chezmoi) | plugin | Dotfiles that chezmoi applies from a repository | `chezmoi` 2.40, `git`, `jq` 1.6 |
| [packages](components/packages) | component | System packages, through the package manager of the machine | the plugin `brew`, `apt`, or `dnf` |
