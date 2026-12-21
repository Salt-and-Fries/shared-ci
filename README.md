# Shared CI

GitHub-hosted validation for public and private callers. The caller owns the checks. Keep project code, reports and credentials out of this public repository.

## Add a project

Save the following as `.github/workflows/remote.yml`. Replace SHA with the full commit ID of a reviewed revision and adjust the default branch and tools. Use a pull request for automatic validation, or dispatch a specific branch in Actions. Reuse the caller on each active development line.

```yaml
name: Remote validation
on:
  pull_request:
  push:
    branches: [main]
  workflow_dispatch:
permissions:
  contents: read
concurrency:
  group: remote-${{ github.ref }}
  cancel-in-progress: true
jobs:
  checks:
    name: Hosted CI
    uses: Salt-and-Fries/shared-ci/.github/workflows/validate.yml@SHA
    with:
      java: '25'
      gradle: wrapper
```

Commit a nonempty `.github/ci/validate.sh` in the calling repository. It runs under Bash with errexit, unset-variable checks and pipefail. For example, use `./gradlew --no-daemon :26.3:fabric:build :26.3:neoforge:build` for a two-loader Gradle project. Select tasks matching the actual project. Preserve regression, compatibility and packaging checks.

- Optional string inputs are `java`, `gradle` (wrapper or a version), `node`, `python`, and `dotnet`. Omit unused tools.
- Set `display: true` for headless client tests with Xvfb and software rendering. Only use clients with automated completion and an explicit assertion of success.
- For integration, performance or other focused tests, call the workflow with `suite: performance` and check in `.github/ci/performance.sh`. Use distinct suite names for multiple jobs. Keep expensive jobs in separate manually dispatched workflows with their own concurrency group.
- Standard jobs time out after 40 minutes. Test commands have 33 minutes. Only default-branch runs write Gradle caches. Keep secrets out of build output, reports and dependency caches. No inherited secrets are needed.
- Results include the checked-out SHA and job status. XML, text, JSON and log files under test-results, surefire-reports, ci-reports and crash-reports, plus JVM crash logs and JUnit XML, are collected for five days. Only publish sanitized data. The extra redaction is best effort. Individual files over 4 MB are excluded and collection fails over 24 MB. Put focused reports under ci-reports. A green compile does not imply any tests executed.

## Verify a change

Use `gh pr checks NUMBER --watch` and `gh run view RUN --log-failed`. Compare the branch head with the run head and the recorded checkout. A pull request normally tests the synthetic merge revision. For exact branch validation use `gh workflow run remote.yml --ref BRANCH`, find the run with `gh run list --workflow remote.yml --commit SHA`, then `gh run watch RUN --exit-status`. Inspect jobs, evidence and skipped suites before claiming success. Require the observed GitHub Actions check on the default branch where rulesets are available. Otherwise verify it before merging manually.

## Optional hosted GPU

Only eligible GitHub organizations with a confirmed spending cap should opt in. Create a dedicated GitHub-hosted Linux GPU runner named linux-gpu in a hosted-only group named github-hosted-gpu. Supply an automated, time-bounded `.github/ci/gpu.sh` in the caller, sanitize its XML under ci-reports/gpu, add a separate job calling gpu.yml at a reviewed SHA, and set the caller repository variable HOSTED_GPU_APPROVED to true. Use a caller concurrency group with cancellation. Only default-branch pushes with relevant graphics changes qualify. GPU jobs are capped at 15 minutes. Do not mark optional GPU jobs as required. No personal or self-hosted runner is needed.

## Maintain this repository

Open a pull request. The self-check lints workflow files, verifies the requested runtimes and display, runs a Java test with Gradle and exercises report collection. Review the evidence artifact, merge passing changes, then update pinned caller SHAs through their own pull requests. Configure the account Actions budget in GitHub billing with stop usage enabled. Workflow timeouts alone cannot enforce an account spending limit.
