# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `client-key` input for client-managed projects. The key is masked and passed to `dotenv pull` through an owner-only temporary file that is removed when the step ends.

### Security
- `export-variables` no longer exports reserved names such as `PATH`, `LD_PRELOAD`, `BASH_ENV` or `GITHUB_*` to later steps; each is skipped with a warning.
- The API key, organization and API URL are passed only to the step that runs `dotenv pull`. They are no longer written to `GITHUB_ENV`, where every later step and action in the job could read the key.

## [1.0.0] - 2026-12-23

### Added
- Initial release of DotEnv GitHub Action
- Support for pulling secrets from DotEnv platform
- Multiple output formats (env, json, yaml, shell, dockerfile)
- Export variables to GitHub environment
- Hierarchical secret management (project/target/environment)
- Variable interpolation support
- Cross-platform compatibility (Linux, macOS, Windows)
- Automatic CLI installation, verified against the release SHA-256 checksums
- Support for custom CLI versions
- Custom API URL support for enterprise/testing

### Security
- Automatic masking of the API key and exported values in logs
- Inputs are validated and passed to shell steps as data, never as code
- Secure API key handling through GitHub Secrets

[1.0.0]: https://github.com/dotenvcloud/action-github/releases/tag/v1.0.0
