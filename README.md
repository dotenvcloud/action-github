# DotEnv GitHub Action

<div align="center">
  [![GitHub release](https://img.shields.io/github/release/dotenvcloud/action-github.svg)](https://github.com/dotenvcloud/action-github/releases)
  [![License](https://img.shields.io/github/license/dotenvcloud/action-github)](LICENSE)
  [![GitHub marketplace](https://img.shields.io/badge/marketplace-dotenv--action-blue?logo=github)](https://github.com/marketplace/actions/dotenv-secrets)
</div>

<p align="center">
  <strong>Securely pull environment variables from DotEnv platform in your GitHub Actions workflows</strong>
</p>

---

> **Not using GitHub Actions?** For container-native CI (GitLab CI, Jenkins,
> Tekton, Argo, …) use the `dotenvcloud/cli` Docker image directly — see the
> [CLI Docker guide](https://github.com/dotenvcloud/cli/blob/main/docs/examples/docker.md).
> This action installs the CLI **binary**, so it runs on Linux, macOS, and
> Windows runners alike.

## 🚀 Quick Start

```yaml
- name: Pull secrets
  uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    target: production
```

## 📋 Prerequisites

1. A DotEnv account ([sign up here](https://dotenv.cloud))
2. An API key (generate in your DotEnv dashboard)
3. Your organization ID (see [Finding your organization ID](#finding-your-organization-id))
4. A project with secrets configured

## 🔧 Setup

### 1. Add your API key and organization ID to GitHub

1. Go to your repository's Settings → Secrets and variables → Actions
2. On the **Secrets** tab, click "New repository secret"
   - Name: `DOTENV_API_KEY`
   - Value: Your DotEnv API key
3. On the **Variables** tab, click "New repository variable"
   - Name: `DOTENV_ORGANIZATION`
   - Value: Your organization ID

### Finding your organization ID

The organization ID is a 26-character identifier (for example `01JABCDEFGHJKMNPQRSTVWXYZ0`).
You can copy it from:

- The dashboard: **Organization → Settings**, field **Organization ID**
- The dashboard: open an API key and select the **Quick Examples** tab
- The CLI: `dotenv org list` (the `ULID` column)

### 2. Add the action to your workflow

```yaml
name: Deploy
on: [push]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Pull DotEnv secrets
        uses: dotenvcloud/action-github@v1
        with:
          api-key: ${{ secrets.DOTENV_API_KEY }}
          organization: ${{ vars.DOTENV_ORGANIZATION }}
          project: myapp
          target: production
          export-variables: true
      
      - name: Use secrets
        run: |
          # Your secrets are now available as environment variables
          echo "API URL is set: $API_URL"
```

## 📖 Usage Examples

### Basic Usage

Pull all secrets for a project:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
```

### With Target Environment

Pull secrets for a specific target (e.g., production, staging):

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    target: production
```

### Full Hierarchy

Pull secrets for project/target/environment:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    target: production
    environment: api
```

### Export as Environment Variables

Export secrets as GitHub environment variables for subsequent steps:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    target: production
    export-variables: true

- name: Use exported variables
  run: |
    echo "Database URL: $DATABASE_URL"
    echo "API Key is available: $API_KEY"
```

Every exported value is masked in logs. Names that would change how later steps run are not exported, and each one produces a warning: `PATH`, `IFS`, `ENV`, `BASH_ENV`, `BASHOPTS`, `SHELLOPTS`, `PS4`, `PROMPT_COMMAND`, `NODE_OPTIONS`, `PYTHONPATH`, `PYTHONSTARTUP`, `PERL5OPT`, `PERL5LIB`, `RUBYOPT`, `RUBYLIB`, `JAVA_TOOL_OPTIONS`, `_JAVA_OPTIONS`, `GIT_SSH`, `GIT_SSH_COMMAND`, and anything starting with `LD_`, `DYLD_`, `GITHUB_`, `RUNNER_`, `ACTIONS_` or `INPUT_`, in any letter case. They are still written to the output file.

### Different Output Formats

Export in JSON format:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    format: json
    output-file: secrets.json
```

Available formats: `env`, `json`, `yaml`, `shell`, `dockerfile`

### Custom Output Location

Write to a specific file:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    output-file: config/.env.production
```

### Variable Interpolation

Resolve variable references:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    resolve: true
```

This will resolve variables like:
```
BASE_URL=https://api.example.com
API_ENDPOINT=${BASE_URL}/v1
```

### Client-Managed Projects

A client-managed project is encrypted with a key the server never sees, so the action needs that key to decrypt. Store it as a secret and pass it as `client-key`:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    client-key: ${{ secrets.DOTENV_CLIENT_KEY }}
```

The key is masked in logs. It is written to an owner-only temporary file for `dotenv pull --client-key`, and the file is removed when the step ends.

### Custom API URL

For enterprise or testing:

```yaml
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    api-url: https://dotenv.enterprise.com
```

### CLI Version (latest / nightly / pinned)

`cli-version` selects which CLI build the action installs. It defaults to `latest`
(the newest stable release). Use `nightly` to track the rolling `main` HEAD —
handy for testing unreleased CLI changes without bumping the action — or pin an
exact version for reproducible builds:

```yaml
# Default — newest stable release (cli-version omitted == 'latest')
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp

# Nightly — rolling main HEAD, to test unreleased CLI changes
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    cli-version: nightly

# Pinned — an exact release for reproducible builds
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    cli-version: '1.2.3'

# Partial — newest release within a major/minor line
- uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    cli-version: '1'      # newest 1.x.x  (also accepts e.g. '1.2' → newest 1.2.x)
```

`cli-version` accepts `latest`, `nightly`, an exact version (`1.2.3`), or a
partial version (`1` resolves to the newest stable `1.x.x`, `1.2` to the newest
stable `1.2.x`). Partial matching ignores pre-releases and compares versions
numerically (so `1.10.0` outranks `1.9.0`).

## 🔑 Inputs

| Input | Description | Required | Default |
|-------|-------------|----------|---------|
| `api-key` | DotEnv API key for authentication | ✅ | - |
| `organization` | Organization ID (ULID) the API key belongs to | ✅ | - |
| `project` | Project name to pull secrets from | ✅ | - |
| `target` | Target environment (e.g., production, staging) | ❌ | - |
| `environment` | Specific environment within target | ❌ | - |
| `output-file` | Path to write the .env file | ❌ | `.env` |
| `format` | Output format (env, json, yaml, shell, dockerfile) | ❌ | `env` |
| `export-variables` | Export secrets as GitHub environment variables | ❌ | `false` |
| `api-url` | Custom API URL | ❌ | - |
| `client-key` | Client key for a client-managed project | ❌ | - |
| `decrypt` | Decrypt secrets | ❌ | `true` |
| `resolve` | Resolve variable interpolation | ❌ | `false` |
| `quiet` | Suppress output | ❌ | `false` |
| `merge` | Merge secrets from all hierarchy levels | ❌ | `true` |
| `cli-version` | CLI build to install: `latest`, `nightly`, exact (`1.2.3`), or partial (`1` → newest `1.x.x`, `1.2` → newest `1.2.x`) | ❌ | `latest` |

## 📤 Outputs

| Output | Description |
|--------|-------------|
| `env-file` | Path to the generated environment file |

## 🏗️ Complete Workflow Examples

### Node.js Application

```yaml
name: Build and Deploy
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
      
      - name: Pull secrets
        uses: dotenvcloud/action-github@v1
        with:
          api-key: ${{ secrets.DOTENV_API_KEY }}
          organization: ${{ vars.DOTENV_ORGANIZATION }}
          project: myapp
          target: production
          export-variables: true
      
      - name: Install dependencies
        run: npm ci
      
      - name: Build
        run: npm run build
        env:
          # Secrets are available as environment variables
          NODE_ENV: production
      
      - name: Deploy
        run: npm run deploy
```

### Docker Build

```yaml
name: Docker Build
on: [push]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Pull secrets for Docker
        uses: dotenvcloud/action-github@v1
        with:
          api-key: ${{ secrets.DOTENV_API_KEY }}
          organization: ${{ vars.DOTENV_ORGANIZATION }}
          project: myapp
          target: production
          output-file: .env.build
      
      - name: Build Docker image
        run: |
          docker build --secret id=dotenv,src=.env.build -t myapp:latest .
```

The file is exposed to the build as a [BuildKit secret](https://docs.docker.com/build/building/secrets/)
and never stored in an image layer. Read it in a `RUN` step of your Dockerfile:

```dockerfile
RUN --mount=type=secret,id=dotenv,target=/app/.env npm run build
```

### Multi-Environment Deployment

```yaml
name: Deploy to Multiple Environments
on:
  push:
    branches: [main, staging]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Determine environment
        id: env
        run: |
          if [ "${{ github.ref }}" == "refs/heads/main" ]; then
            echo "target=production" >> $GITHUB_OUTPUT
          else
            echo "target=staging" >> $GITHUB_OUTPUT
          fi
      
      - name: Pull environment-specific secrets
        uses: dotenvcloud/action-github@v1
        with:
          api-key: ${{ secrets.DOTENV_API_KEY }}
          organization: ${{ vars.DOTENV_ORGANIZATION }}
          project: myapp
          target: ${{ steps.env.outputs.target }}
          export-variables: true
      
      - name: Deploy
        run: |
          echo "Deploying to ${{ steps.env.outputs.target }}"
          ./deploy.sh
```

## 🔒 Security Best Practices

### API Key Management
1. **Never commit your API key** - Always use GitHub Secrets
2. **Use least privilege** - Create API keys with minimal required permissions
3. **Rotate keys regularly** - Update your API keys periodically
4. **Use organization-specific keys** - Don't share API keys across organizations

### Action Security
1. **Pin to specific versions** - Use `@v1.0.0` instead of `@v1` for production
2. **Review action code** - This action is open source, review the code before use
3. **Limit workflow permissions** - Use minimal GitHub token permissions:
   ```yaml
   permissions:
     contents: read  # Only if needed
   ```

### Secret Protection
1. **Automatic masking** - The action masks your API key and secret values in logs
2. **Use specific targets** - Pull only the secrets you need for each environment
3. **Avoid debug mode** - Don't enable debug logging in production workflows
4. **Clean up files** - Remove `.env` files after use in CI/CD:
   ```yaml
   - name: Clean up
     if: always()
     run: rm -f .env
   ```

### Input Validation
The action validates all inputs to prevent injection attacks:
- Project/target/environment names must contain only alphanumeric characters, dash, underscore, and dot
- Maximum length of 100 characters per name
- No path traversal patterns allowed

### Network Security
1. **HTTPS by default** - The default API URL uses HTTPS; `api-url` also accepts `http://` for local testing
2. **Checksum verification** - The CLI download is verified against the release's published SHA-256 checksums
3. **GitHub token for downloads** - Uses GitHub token to avoid rate limits

## 🧪 Testing Locally

You can test the action locally using [act](https://github.com/nektos/act):

```bash
act -s DOTENV_API_KEY=your-api-key
```

## 🐛 Troubleshooting

### Authentication Failed

```
Error: Authentication failed
```

**Solution**: Verify your API key is correct and has the necessary permissions.

### Organization Required

```
❌ Error: organization is required (the organization ID shown in the dashboard)
```

**Solution**: Set the `organization` input to your organization ID. See [Finding your organization ID](#finding-your-organization-id).

### Project Not Found

```
Error: Project 'myapp' not found
```

**Solution**: Ensure the project exists and your API key has access to it.

### No Secrets Found

```
Warning: No secrets found for myapp/production
```

**Solution**: Check that secrets are configured for the specified hierarchy level.

### CLI Installation Failed

```
Error: Failed to install DotEnv CLI
```

**Solution**: Check your GitHub Actions runner has internet access. Try specifying a specific CLI version.

### Windows Runners

The action works on Windows runners, but uses bash shell for all operations. GitHub-hosted Windows runners include Git Bash. For self-hosted Windows runners, ensure Git Bash is installed.

### Invalid Input Characters

```
Error: Project name contains invalid characters
```

**Solution**: Use only alphanumeric characters, dash, underscore, and dot in project/target/environment names.

## 📝 Advanced Configuration

### Using with Matrix Builds

```yaml
strategy:
  matrix:
    environment: [staging, production]
    region: [us-east-1, eu-west-1]

steps:
  - uses: dotenvcloud/action-github@v1
    with:
      api-key: ${{ secrets.DOTENV_API_KEY }}
      organization: ${{ vars.DOTENV_ORGANIZATION }}
      project: myapp
      target: ${{ matrix.environment }}
      environment: ${{ matrix.region }}
```

### Conditional Secret Loading

```yaml
- name: Pull secrets (if not PR)
  if: github.event_name != 'pull_request'
  uses: dotenvcloud/action-github@v1
  with:
    api-key: ${{ secrets.DOTENV_API_KEY }}
    organization: ${{ vars.DOTENV_ORGANIZATION }}
    project: myapp
    target: production
```

## 🤝 Contributing

Contributions are welcome! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links

- [DotEnv Platform](https://dotenv.cloud)
- [DotEnv CLI](https://github.com/dotenvcloud/cli)
- [Documentation](https://dotenv.cloud/documentation)

## 💬 Support

- 📧 Email: support@dotenv.cloud
- 🐛 Issues: [GitHub Issues](https://github.com/dotenvcloud/action-github/issues)

---

<p align="center">
  Made with ❤️ by the <a href="https://dotenv.cloud">DotEnv</a> team
</p>