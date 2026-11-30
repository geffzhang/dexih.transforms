# .NET 10 and .NET 11 Upgrade Design

## Status

Approved design; implementation has not started.

## Context

The solution is pinned to .NET SDK 6.0.101 in `global.json`. Most active library projects target `netstandard2.1`, one targets `netstandard2.0`, and test projects target `netcoreapp2.1` or `netcoreapp3.1`. The sample also targets `netcoreapp3.1`. AppVeyor currently builds, tests, and publishes the packages and release artifacts.

As of 2026-11-30, the latest published SDKs are .NET 10 SDK 10.0.404 and .NET 11 SDK 11.0.100:

- [.NET 10 downloads](https://dotnet.microsoft.com/en-us/download/dotnet/10.0)
- [.NET 11 downloads](https://dotnet.microsoft.com/en-us/download/dotnet/11.0)

## Goals

- Support both .NET 10 and .NET 11 from the active solution.
- Upgrade all active project dependencies to the latest stable versions compatible with those targets.
- Replace AppVeyor with GitHub Actions for builds, tests, and existing package/release publishing.
- Clearly mark the loss of compatibility with older .NET consumers as a major package release.

## Scope and compatibility

- Retarget every active library project in the solution, every test project under `test` (including test projects not listed in the solution), and the solution's sample to `net10.0;net11.0`.
- Remove all .NET Standard and older .NET Core target frameworks from active projects.
- Exclude archived projects and non-solution source projects, including `src/dexih.connections.dynamodb` and `src/dexih.connections.webservice.soap`.
- Update active packages from `VersionPrefix` 1.0.1 to 2.0.0, including internal package references that must stay aligned.
- Update directly declared NuGet dependencies across active projects to the latest stable releases compatible with both target frameworks. Do not introduce prerelease dependencies.
- Adapt code only where required by framework or dependency changes to preserve existing behavior. Replace unsupported dependencies only when required to keep the active projects building and testing.
- Update `build_all.sh` and `build_packages.sh` to use the current solution and supported target frameworks instead of stale `netstandard1.3` targets and nonexistent project paths.

The new packages will no longer support .NET 9 and earlier consumers. This is an intentional breaking change.

## SDK and build configuration

- Pin the repository SDK in `global.json` to .NET 11 SDK 11.0.100, the latest published SDK at design approval.
- Keep project target frameworks explicit and multi-targeted. Avoid adding unrelated project-wide abstractions or central package management.
- Update the README to state the new target frameworks and package compatibility change.

## GitHub Actions

Replace AppVeyor with GitHub Actions for pull request validation, trusted-branch validation, and releases:

- Build active solution projects and run tests separately for `net10.0` and `net11.0`.
- Require successful restore, build, and test steps. Each target framework must execute a nonzero test count.
- Provision the database and storage services needed by integration tests, including SQL Server, MySQL, PostgreSQL, MongoDB, and an Azure Storage-compatible test service.
- Store external service credentials and publishing tokens only in GitHub Actions Secrets. Never commit credentials.
- Run credential-dependent integration tests only in trusted contexts where secrets are available. Do not expose secrets to code from fork pull requests; run the other tests there.
- Preserve existing package and GitHub Release behavior. Publish each DB2, Excel, Mongo, Oracle, and ML deployment zip for both TFMs, adding an explicit TFM suffix to each artifact name. Keep the ML operating-system/RID variants for Windows x64, Linux x64, and macOS x64. The `test` branch publishes `2.0.0-CI#####` suffixed packages; the `release` branch publishes stable `2.0.<run_number>` packages and release artifacts. Move publishing credentials to GitHub Secrets.
- Remove the obsolete AppVeyor configuration after the equivalent Actions workflows have been verified.

## Dependency and package validation

The workflow must fail explicitly on restore, compilation, test, or packaging errors. Package validation must confirm that active NuGet packages contain assets for `net10.0` and `net11.0` and no legacy target frameworks.

Validation should include:

1. Restore and build the complete solution with the pinned SDK.
2. Run the test suite for each target framework and confirm tests actually ran.
3. Build and inspect active NuGet packages for the expected target-framework assets and version.
4. Verify the GitHub Actions release workflow produces the expected NuGet packages and platform-specific ML artifacts without relying on AppVeyor.

## Non-goals

- Maintaining .NET Standard compatibility or supporting consumers on .NET 9 and earlier.
- Migrating archived projects.
- Unrelated refactoring or behavior changes.
- Introducing prerelease dependencies.
