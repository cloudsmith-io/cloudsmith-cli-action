# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
---

## [3.6.0] - 2026-12-16
---
### Added

- Sign SLSA build provenance for the action files of each release. The release includes the `attestation.json` bundle. See [Verify an action release](README.md#verify-an-action-release).

## [3.5.1] - 2026-12-10
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.32.3.

## [3.5.0] - 2026-12-09
---
### Added

- The `configure-environment` input. Set it to `false` to keep the CLI off `PATH` and the `CLOUDSMITH_*` variables out of the job environment. The results are then step outputs only.

## [3.4.1] - 2026-12-04
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.32.2.

## [3.4.0] - 2026-12-04
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.32.1.

### Fixed

- A Cloudsmith CLI release with a new major version now releases a new major version of the action. For example, Cloudsmith CLI 2.0.0 releases `v4`, and the `v3` tag keeps Cloudsmith CLI 1.x.

## [3.3.1] - 2026-11-26
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.32.0.

## [3.3.0] - 2026-11-24
---
### Changed

- Export the non-deprecated CLI environment variables: `oidc-namespace` now sets `CLOUDSMITH_WORKSPACE` (was `CLOUDSMITH_ORG`), `api-proxy` sets `CLOUDSMITH_PROXY` (was `CLOUDSMITH_API_PROXY`), and `api-ssl-verify` sets `CLOUDSMITH_SSL_VERIFY` (was `CLOUDSMITH_WITHOUT_API_SSL_VERIFY`). This removes the CLI's deprecation warnings. Older pinned CLI versions ignore variables they do not support: `CLOUDSMITH_WORKSPACE` needs CLI 1.27.0+, and `CLOUDSMITH_PROXY` and `CLOUDSMITH_SSL_VERIFY` need CLI 1.30.0+.

## [3.2.5] - 2026-11-23
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.31.4.

## [3.2.4] - 2026-11-17
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.31.3.

## [3.2.3] - 2026-11-12
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.31.1.

## [3.2.2] - 2026-11-11
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.31.0.

## [3.2.1] - 2026-10-28
---
### Changed

- Pin the default `cli-version` to Cloudsmith CLI 1.30.1.

## [3.2.0] - 2026-10-27
---
### Changed

- `cli-version` now defaults to a pinned Cloudsmith CLI version (1.30.0) instead of `latest`. A workflow that pins this action to a commit SHA now installs the same CLI version on every run. Set `cli-version: latest` to keep the previous floating behavior.
- Each Cloudsmith CLI release now opens a pull request that pins the new CLI version. When the pull request merges, the action publishes a patch release, or a minor release if unreleased changes are pending, and moves the `v3` tag.

## [3.1.1] - 2026-09-10
---
### Fixed

- `export-auth-token` with OIDC: a second invocation of the action no longer reuses the token that an earlier invocation exported. The credential helper inherited `CLOUDSMITH_API_KEY` from the environment and returned it unchanged, so setup for a second organization kept the first organization's credential. The wrapper scripts now clear the inherited `CLOUDSMITH_API_KEY` before they call the helper. An explicit `api-key` input is still honored.

## [3.1.0] - 2026-08-03
---
### Added

- `export-auth-token` now resolves the effective credential through `cloudsmith credential-helper generic`, validates its version-1 JSON response, exports `password` as `CLOUDSMITH_API_KEY`, exports the helper's `username` as `CLOUDSMITH_USERNAME`, and preserves the masked `oidc-token` compatibility output. `oidc-auth-only` remains a deprecated alias that enables the same flow.

## [3.0.0] - 2026-07-30
---
### Breaking Changes

- **Composite action** - The action is now a composite action that installs the standalone Cloudsmith CLI binary via bundled installer scripts. No Python or Node.js runtime is required.
- **CLI-native OIDC** - The CLI performs the OIDC token exchange on its first authenticated command; the action only exports `CLOUDSMITH_ORG`, `CLOUDSMITH_SERVICE_SLUG`, and `CLOUDSMITH_OIDC_AUDIENCE`. The default audience remains `https://github.com/{repository-owner}`.
- **Removed inputs** - `pip-install`, `oidc-auth-only`, `oidc-auth-retry`, `oidc-token-validate`, and `executable-path`. See the README migration table.
- **Removed output** - `oidc-token`. The action never holds a Cloudsmith token.
- **No config file** - `api-host`, `api-proxy`, `api-ssl-verify`, and `api-user-agent` are exported as `CLOUDSMITH_*` environment variables instead of being written to a config file.

### Added

- `install-directory` input to control where versioned CLI installations live.
- `verify-auth` input to run `cloudsmith whoami` after setup.
- `cli-version`, `target`, `cli-path`, and `bin-directory` outputs.
- Linux ARM64 (glibc and musl) and macOS ARM64 support via the standalone binaries.

## [2.0.3] - 2026-05-08
---
### Security

- Mask the OIDC-issued Cloudsmith API token as a secret so it is replaced with `***` in any subsequent workflow log line. The token was previously exported via `core.exportVariable("CLOUDSMITH_API_KEY", token)` and `core.setOutput('oidc-token', token)` without first calling `core.setSecret(token)`, so a downstream step that printed `$CLOUDSMITH_API_KEY` (e.g. via `set -x` or accidental `echo`) would leak the bearer token in clear text.

### Fixed

- `pip-install: 'true'`: the Cloudsmith Python index URL is now actually forwarded to `pip install`. Previously, `--index-url=...` was passed as the third positional argument to `@actions/exec`'s `exec()` (which is the **options** object, not extra CLI args), so the flag was silently dropped and `cloudsmith-cli` was resolved from PyPI alone. The flag is now passed inside the args array as `--extra-index-url=...`, so pip searches both PyPI and the Cloudsmith index when resolving `cloudsmith-cli` and its transitive dependencies (`click`, `click-configfile`, etc.).

## [2.0.1] - 2025-12-23
---
### Changed

- Replaced `axios` with native Node Fetch

## [2.0.0] - 2025-12-19
---
### Breaking Changes

- **Node.js requirement updated to 24+** - The action now requires Node.js 24 or higher. If you're using this action, GitHub Actions will automatically use Node 24 runtime. For development and testing, ensure you have Node 24+ installed.
- **OIDC audience default changed** - The `oidc-audience` input now defaults to `https://github.com/{org-name}` (using `GITHUB_REPOSITORY_OWNER`) instead of the generic `api://AzureADTokenExchange`. This provides organization-specific audience claims for better security. If you are currently relying on the old default and using the `aud` claim for validation, you must either update your validation logic or explicitly set `oidc-audience: 'api://AzureADTokenExchange'` to maintain the previous behavior.

### Changed

- Updated `action.yml` to use `node24` runtime
- Updated test workflows to run on Node 24
- Updated documentation to v2
- OIDC Audience defaults to `https://github.com/{org-name}` from `api://AzureADTokenExchange`
- Replaced `axios` with native `fetch` API to fix Node.js 24 `url.parse()` deprecation warning (DEP0169) and reduce bundle size

## [1.0.0] - 2024
---
### Initial Release

- Install Cloudsmith CLI via pip or executable download
- OIDC authentication support
- API Key authentication support
- OIDC-only authentication mode
- Configurable retry logic for OIDC authentication
- CLI configuration options (api-host, api-proxy, api-ssl-verify, api-user-agent)
- Support for Linux, macOS, and Windows runners
- Node 20 runtime support

[1.0.0]: https://github.com/cloudsmith-io/cloudsmith-cli-action/releases/tag/v1.0.0
