# Style & Validation

## Linter Configuration (`lint_config`)

- Scope: application
- Level: 1
- Skippable: false
- Description: Project has a linter configured to catch code quality issues

Linter configured – Project has a linter or static analyzer configured to catch code quality issues. Common examples: ESLint (.eslintrc.*, eslint.config.*) for TS/JS; ruff/flake8 (pyproject.toml, .flake8, ruff.toml) for Python; Checkstyle, PMD, SpotBugs, or Error Prone in pom.xml or build.gradle(.kts) for Java; SonarQube/SonarCloud (sonar-project.properties, .sonarcloud.properties, or "sonar" in CI workflows). Other equivalent tools also satisfy this criterion.

## Type Checker (`type_check`)

- Scope: application
- Level: 1
- Skippable: false
- Description: Project uses static type checking

Type checker – Project uses static type checking. Examples: tsconfig.json with "strict": true for TypeScript, mypy.ini or [tool.mypy] in pyproject.toml for Python, and javac through a Maven or Gradle compile/check task for Java. Statically typed languages such as Java satisfy this criterion when their normal build invokes the compiler.

## Code Formatter (`formatter`)

- Scope: application
- Level: 1
- Skippable: false
- Description: Project uses an automated code formatter

Formatter – Project uses an automated code formatter. Examples: Oxfmt (.oxfmtrc.json) or Prettier (.prettierrc*) for TS/JS, Black ([tool.black] in pyproject.toml) for Python, and Spotless, google-java-format, Palantir Java Format, or Spring Java Format in Maven/Gradle configuration for Java.

## Pre-commit Hooks (`pre_commit_hooks`)

- Scope: application
- Level: 2
- Skippable: false
- Description: Project uses pre-commit hooks to enforce quality checks

Pre-commit hooks – Project runs quality checks through Git hooks. Examples: Husky/lint-staged for TS, .pre-commit-config.yaml with ruff/black for Py, Lefthook, or checked-in hook scripts that invoke Maven/Gradle validation for Java. CI-only checks do not satisfy this criterion.

## Strict Typing (`strict_typing`)

- Scope: application
- Level: 2
- Skippable: true
- Description: TypeScript strict mode or mypy strict mode is enabled

Strict typing enabled – Project uses strict type checking. Common approaches: TypeScript tsconfig.json with "strict": true, Python mypy strict mode in mypy.ini or pyproject.toml, SonarQube/SonarCloud for TypeScript (has type-related rules that complement strict mode; verify it is not explicitly disabled in sonar properties). Other type checkers or strict mode configurations also satisfy this criterion. For Java, successful compilation already satisfies type_check, so skip this separate criterion instead of scoring the same compiler evidence twice. Also skip other languages that have no distinct stricter mode.

## Naming Consistency (`naming_consistency`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Consistent naming conventions enforced across the codebase

Naming consistency – Consistent naming conventions are enforced. Common approaches: ESLint @typescript-eslint/naming-convention rule, pylint naming-style rules, Java Checkstyle naming modules or PMD naming rules, explicit naming conventions documented in AGENTS.md or CONTRIBUTING.md (e.g., "use camelCase for functions"), SonarQube/SonarCloud (has naming convention rules enabled by default in quality profiles; verify it is not explicitly disabled in sonar properties). Other linter rules, code quality tools, or documented conventions that enforce naming standards also satisfy this criterion.

## Cyclomatic Complexity (`cyclomatic_complexity`)

- Scope: application
- Level: 5
- Skippable: false
- Description: Code maintains reasonable complexity thresholds

Cyclomatic complexity – Code complexity is analyzed and monitored. Common tools: ESLint complexity, lizard or radon for Python, gocyclo or go-critic for Go, PMD CyclomaticComplexity/CognitiveComplexity or Checkstyle CyclomaticComplexity/NPathComplexity for Java, and SonarQube/SonarCloud. Other analyzers or CI checks that enforce thresholds also satisfy this criterion.

## Large File Detection (`large_file_detection`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Tooling detects/prevents overly large files

Large file detection – Check for tooling that detects/prevents overly large files (language-agnostic). PASS if ANY ONE of the following exists: 1) Git hooks checking file size or line count (husky, pre-commit, custom scripts). 2) CI job that flags files over a threshold. 3) .gitattributes with LFS for large binary files. 4) Linter rules for file size (ESLint max-lines for JS/TS, pylint max-module-lines for Python, or equivalent). 5) Code quality platform with file size/complexity checks.

## Dead Code Detection (`dead_code_detection`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Dead code detection tooling configured

Dead code detection – Tooling detects unused/dead code. PASS if ANY ONE of the following exists: 1) JS/TS: knip, unimported, or ESLint import/no-unused-modules. 2) Python: vulture or dead. 3) Go: deadcode or staticcheck. 4) Rust: cargo-udeps. 5) Java: SpotBugs or PMD with unused code rules. 6) SonarQube/SonarCloud (has built-in unused code detection enabled by default; verify it is not explicitly disabled in sonar properties). 7) Any other dead code detector, CI check, or pre-commit hook that flags unused code. Check for config files at both repo root and app level (e.g., knip.json, .eslintrc, pyproject.toml). For monorepos, if a tool is configured at the repo root, read its config to determine which applications it covers (e.g., workspaces or include/exclude patterns) and count covered apps as passing.

## Duplicate Code Detection (`duplicate_code_detection`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Duplicate code (DRY) detection tooling configured

Duplicate code detection – Tooling detects copy-paste or duplicate code to enforce DRY (Don't Repeat Yourself) principles. Common tools: jscpd (in CI or pre-commit), PMD CPD for Java, SonarQube/SonarCloud (has built-in CPD enabled by default; verify it is not explicitly disabled in sonar properties). Other duplication detectors, CI checks, or pre-commit hooks that flag duplicate code also satisfy this criterion.

## Code Modularization Enforcement (`code_modularization`)

- Scope: application
- Level: 4
- Skippable: true
- Description: Tooling enforces code modularization and boundaries

Code modularization – Check for tooling that enforces code modularization and boundaries. Skip for small projects where module boundaries are not meaningful, or Rust codebases (compiler enforces visibility). PASS if ANY ONE of the following exists: 1) JS/TS: eslint-plugin-boundaries, eslint-plugin-import/no-restricted-paths, dependency-cruiser, Nx module boundaries. 2) Java: ArchUnit configured for architecture tests. 3) Go: `internal/` package directories used (compiler-enforced boundaries). 4) Python: import-linter configured. 5) C#: ArchUnitNET. 6) Architectural fitness functions or layer enforcement in CI.

## Technical Debt Tracking (`tech_debt_tracking`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Tooling tracks technical debt markers

Tech debt tracking – Tooling tracks technical debt markers. Common approaches: TODO/FIXME scanner in CI, TODO comments required to link to issues (e.g., TODO(TICKET-123) enforcement), language-specific linter rules (eslint-plugin-no-unsanitized-todo, pylint fixme), SonarQube/SonarCloud (has built-in technical debt tracking via SQALE methodology enabled by default; verify it is not explicitly disabled in sonar properties). Other tech debt tracking tools, code quality platforms, or documented tracking systems also satisfy this criterion.

## N+1 Query Detection (`n_plus_one_detection`)

- Scope: application
- Level: 4
- Skippable: true
- Description: N+1 query detection tooling configured

N+1 query detection – Check for N+1 query detection tooling. Look for: 1) bullet gem for Rails. 2) nplusone for Python/Django. 3) DataLoader pattern usage (graphql-dataloader). 4) ORM query logging with analysis. 5) Database query analysis in tests. 6) APM with slow query detection configured. PASS if any N+1 detection mechanism exists. Skip for apps without database/ORM usage (e.g., frontend-only apps, libraries, static sites).

# Build System

## Build Command Documentation (`build_cmd_doc`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Project documents how to build the code

Build command documented – README/AGENTS.md documents the repository build or package command. Examples: `npm run build` for TS/JS, `pip install -r requirements.txt` for Python, `./mvnw package` for Maven, or `./gradlew build` for Gradle.

## Dependencies Pinned (`deps_pinned`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Project pins dependencies to specific versions

Dependencies pinned – lockfile committed (package-lock.json, yarn.lock, pnpm-lock.yaml) for TS; requirements.txt with == pins or poetry.lock for Py. For Java, fixed dependency and plugin versions, Maven dependencyManagement/BOMs, Gradle version catalogs, or Gradle dependency locking satisfy this criterion. Commit Maven/Gradle wrapper files. Dynamic versions such as LATEST, RELEASE, SNAPSHOT, or `1.+` do not count.

## VCS CLI Tools (`vcs_cli_tools`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Version control CLI tools are installed and authenticated for automated checks

VCS CLI tools available – Check if `gh` (GitHub CLI), `glab` (GitLab CLI), or equivalent version control CLI is installed and authenticated. Run `gh auth status` or `glab auth status` to verify. This is a prerequisite for many Level 3+ checks including branch protection, CI metrics, deployment frequency, security scanning, and automated reviews. Without authenticated CLI access, those checks must fall back to less reliable file-based inference.

## Automated PR Review Generation (`automated_pr_review`)

- Scope: repository
- Level: 2
- Skippable: true
- Description: System automatically generates code review comments on pull requests

Automated PR review generation – Check for automation that generates code review comments on PRs. If `gh` or `glab` CLI is available and authenticated, run `gh pr list --state all --limit 10 --json reviews,comments` to verify bots/automation are posting review comments (not just status checks). Look for danger.js, droid exec reviews, custom GitHub Actions comments, or AI-powered review bots. Key is automation that GENERATES review content, not just runs checks. Skip if `gh`/`glab` CLI is not available or not authenticated.

## Agentic Development (`agentic_development`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: AI agents are integrated into the development workflow

Agentic development detected – Look for evidence that AI agents are part of the development workflow. Check: 1) Git history for agent co-authorship: `git log --format='%an|||%ae|||%s|||%b' -100` and search for AI coding agent identifiers in author/co-author fields. Common patterns include AI tool names (often with '[bot]' suffix) in author fields or 'Co-authored-by' headers (e.g., 'factory-droid[bot]', 'Claude Code'). Note: dependency bots like dependabot or renovate do not count. Also note that these examples are non-exhaustive - look for any AI coding agent identifiers. Optional: if `gh` CLI available, use `gh pr list --json commits` for more reliable co-author detection. 2) CI/CD workflows that invoke agents for reviews, code generation, or documentation. 3) Scripts/Makefiles with agent CLI commands (e.g., droid exec). 4) Agent configuration directories, skills, or hooks (e.g., .factory/droids/, .factory/skills/, .factory/hooks/). Need at least one strong evidence point showing agents actively participate in development.

## Fast CI Feedback (`fast_ci_feedback`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: CI pipeline provides feedback in under 10 minutes

Fast CI feedback – CI pipeline provides feedback in under 10 minutes. If `gh` or `glab` CLI is available and authenticated, run `gh pr list --state merged --limit 20 --json statusCheckRollup`. For each PR, find all status checks in statusCheckRollup array and calculate CI duration from earliest startedAt to latest completedAt or updatedAt (ISO8601 timestamps). Example: if checks start at 10:00:00Z and finish at 10:06:00Z, CI duration is 6 minutes. Verify average CI duration is under 10 minutes for typical PRs. IMPORTANT: Calculate CI check duration, NOT PR merge time (createdAt to mergedAt). Focus on the primary CI workflow that runs on PRs. Skip if `gh`/`glab` CLI is not available or not authenticated.

## Build Performance Tracking (`build_performance_tracking`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: Build duration is measured and optimized

Build performance tracking – Build duration is measured and optimized. If `gh` or `glab` CLI is available and authenticated, use `gh run view --log` or `gh pr view --json statusCheckRollup` to analyze build step timing. Also check for: 1) Build caching configured (turbo cache, nx cache, webpack cache, buildx cache, Gradle local or remote build cache, Maven build cache). 2) Build metrics exported to monitoring or Develocity/Gradle Enterprise build scans. 3) Evidence of build optimization (parallel builds, incremental builds, Gradle configuration cache). Verify deliberate performance monitoring exists, not just builds that happen to run. Skip if `gh`/`glab` CLI is not available or not authenticated and no other build performance evidence exists.

## Deployment Frequency (`deployment_frequency`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: System deploys multiple times per week with automation

Frequent deployments – System deploys multiple times per week with automation. If `gh` or `glab` CLI is available and authenticated, run BOTH: 1) `gh release list --limit 30` to check for release-based deploys. 2) For workflow-based deploys, first list workflows with `ls .github/workflows/ | grep -i deploy` to find deploy workflow filenames, then run `gh run list --workflow={exact-name}.yml --limit 30` for each (gh CLI does not support wildcards in --workflow). Alternatively, run `gh run list --limit 50` and filter for deploy-related workflows. Some orgs use releases, others use workflow runs - either is valid. Count successful deploys from both sources combined and verify multiple deploys per week minimum. Also verify deployment automation (auto-deploy on merge, CD pipelines). This is about culture of frequent shipping. Skip if `gh`/`glab` CLI is not available or not authenticated.

## Single Command Setup (`single_command_setup`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: One command gets you from clone to running dev server

Single command setup – README, AGENTS.md, or SKILLS documents one command or a short sequence from fresh clone to a running development target. Examples: 'npm install && npm run dev', 'make dev', './mvnw spring-boot:run', or './gradlew bootRun'.

## Feature Flag Infrastructure (`feature_flag_infrastructure`)

- Scope: repository
- Level: 4
- Skippable: false
- Description: Feature flag system configured for safe rollouts

Feature flag infrastructure – LaunchDarkly, Statsig, Unleash, GrowthBook, or custom feature flag system is configured. Enables agents to ship changes behind toggles, reducing risk of agent-authored code affecting all users immediately.

## Release Notes Automation (`release_notes_automation`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Automated release notes or changelog generation

Release notes automation – Automated release notes or changelog generation exists. Does not need to run on every commit - can be periodic (weekly/release-based) via semantic-release, standard-version, changesets, GitHub releases, or custom scripts. Ensures agent contributions are documented.

## Progressive Rollout (`progressive_rollout`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: Canary or percentage-based deployments configured

Progressive rollout – Canary deployments, percentage-based rollouts, or ring deployments are configured. Allows agent-shipped changes to reach a small percentage of users first, catching issues before full rollout. Skip if not an infra repo.

## Rollback Automation (`rollback_automation`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: One-click or automated rollback capability

Rollback automation – One-click or automated rollback capability exists and is documented. If an agent ships a bad change, the system can quickly revert without manual intervention or deep investigation. Skip if not an infra based repo.

## Monorepo Tooling (`monorepo_tooling`)

- Scope: repository
- Level: 2
- Skippable: true
- Description: Monorepo build tools properly configured

Monorepo tooling – For monorepos: check for multi-package/module/workspace configuration that defines boundaries between components. Examples by ecosystem: JS/TS (npm/yarn/pnpm workspaces, Turborepo, Nx, Lerna), Python (pants, poetry multi-package), Go (go.work), Rust (Cargo workspaces), Java (Maven multi-module, Gradle multi-project), or language-agnostic tools (Bazel, Buck2, moon). Advanced build tools with caching and task orchestration are recommended for larger monorepos but not required. PASS if any monorepo tooling is configured. Skip for single-application repos.

## Heavy Dependency Detection (`heavy_dependency_detection`)

- Scope: application
- Level: 4
- Skippable: true
- Description: Bundle size analysis and heavy dependency detection

Heavy dependency detection – Check for bundle size analysis and heavy dependency detection. Look for: 1) Bundle analyzer configured (webpack-bundle-analyzer, @next/bundle-analyzer, rollup-plugin-visualizer). 2) Size limit tools (size-limit, bundlesize, bundlewatch). 3) Import cost IDE extension configuration. 4) CI job that reports bundle size changes. 5) Lighthouse CI for performance budgets. PASS if any bundle/dependency size analysis is configured. Skip for non-bundled applications (e.g., backend services, CLI tools, server-side apps).

## Unused Dependencies Detection (`unused_dependencies_detection`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Tooling detects unused dependencies

Unused dependencies detection – Check for tooling that detects unused dependencies in any language. PASS if ANY ONE of the following exists: 1) JS/TS: depcheck, npm-check, or knip configured. 2) Python: deptry or pip-extra-reqs. 3) Go: `go mod tidy` in CI (ensures go.mod only has used deps). 4) Rust: cargo-udeps. 5) Java/Maven: `mvn dependency:analyze` in CI. 6) Java/Gradle: dependency-analysis plugin. 7) Any CI job or pre-commit hook that checks for unused dependencies.

## Version Drift Detection (`version_drift_detection`)

- Scope: repository
- Level: 3
- Skippable: true
- Description: Tooling detects dependency version drift across packages

Version drift detection – Check for tooling that detects or enforces dependency version consistency across build modules. Look for: 1) syncpack or manypkg. 2) Renovate/Dependabot grouping rules that identify drift. 3) Custom CI comparisons. 4) Nx/Turborepo constraints. 5) For Java, a build-wide check that compares dependency declarations or resolved graphs across modules, or shared BOM/platform/catalog constraints applied to every module with validation that rejects overrides. Per-module Maven dependencyConvergence or requireUpperBoundDeps, Gradle failOnVersionConflict, and separate dependency locks inspect one graph at a time and do not prove sibling-module consistency. A Maven BOM/dependencyManagement block or Gradle version catalog alone centralizes versions but does not prove drift detection. This concerns build modules, not application count. Skip only for repositories with one build package/module.

## Release Automation (`release_automation`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Automated release/deployment pipelines configured

Release automation – Check for automated release/deployment pipelines. Look for: 1) CD pipeline in .github/workflows (deploy on merge to main). 2) semantic-release or similar configured. 3) GitOps setup (ArgoCD, Flux manifests). 4) Automated Docker image publishing. 5) Release-please or changesets automation. PASS if releases/deployments are automated rather than manual.

## Dead Feature Flag Detection (`dead_feature_flag_detection`)

- Scope: repository
- Level: 3
- Skippable: true
- Description: Tooling detects stale/dead feature flags

Dead feature flag detection – Check for tooling that detects stale/dead feature flags. Look for: 1) Feature flag platform with stale flag detection (LaunchDarkly code references, Statsig stale detection). 2) Custom scripts that grep for flag usage and compare to flag definitions. 3) CI job that reports on flag age or usage. 4) Documentation of flag lifecycle/cleanup process. PASS if any dead flag detection mechanism exists. PREREQUISITE: feature_flag_infrastructure must pass.

# Testing

## Unit Tests Exist (`unit_tests_exist`)

- Scope: application
- Level: 1
- Skippable: false
- Description: Project has unit tests

Unit tests present – Examples: *.test.ts or __tests__/ for TS/JS and tests/test_*.py for Python. For Java, inspect src/test/java and a bounded sample of files ending in Test.java or Tests.java. Also inspect custom Maven/Gradle test source sets.

## Integration Tests Exist (`integration_tests_exist`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Project has integration or end-to-end tests

Integration tests present – Examples: cypress/ or playwright.config.ts for TS/JS; tests/integration/ or Behave .feature files for Python; *IT.java, src/integrationTest/java, Maven Failsafe, Gradle integration test suites, @SpringBootTest, or Testcontainers tests for Java.

## Unit Tests Runnable (`unit_tests_runnable`)

- Scope: application
- Level: 2
- Skippable: true
- Description: Unit tests can be run locally with a simple command

Tests runnable locally – Use one direct, bounded Execute command. Set the Execute timeout field; do not put shell output controls after the test runner. Forbidden evidence-command text includes `2>&1`, `|`, `head`, `tail`, `tee`, and the shell `timeout` command. The Execute tool captures output and preserves the runner exit status. For TS/JS, use a runner-native list or collection mode and confirm it lists tests without PASS/FAIL results or an executed-test count. Inspect package.json first. A test-file argument to a package script is not sufficient because the script can still run its complete configured suite. BAD: `npm test -- test/foo.test.ts | head` can execute the full configured suite and hide the runner exit status. When the test script invokes Jest, GOOD: `npm test -- --listTests`; for Vitest, GOOD: `npx --no-install vitest list`. Do not execute TS/JS tests. For Python, select one existing test file from the bounded unit_tests_exist sample and run `python -m pytest --collect-only <test-file>`; successful collection is sufficient, so do not execute tests. If uv or tox is unavailable but Python and pytest are installed, use this direct command instead of skipping. For Java, select one existing test from the bounded unit_tests_exist sample. For Gradle, BAD: `./gradlew test --tests ExampleTest --dry-run` does not prove test execution. GOOD: `./gradlew --rerun-tasks test --tests <TestClass>`, replacing `test` with `<module>:test` when needed. For Maven, run `./mvnw -Dtest=<TestClass> test`. For a Maven module, run `./mvnw -f <module>/pom.xml -Dtest=<TestClass> test`. Never pass Gradle's `--rerun-tasks` option to Maven. Pass Java only if the direct command exits zero and the selected test task runs. A Gradle test task marked UP-TO-DATE, FROM-CACHE, SKIPPED, or NO-SOURCE does not prove execution. Java task-listing, dry-run, and compile-only commands also do not pass. Do not run the full suite. If the command reports an unavailable, invalid, or incompatible JDK, correct an evident environment issue once and retry. Skip only if the required JDK remains unavailable. For other ecosystems, skip only when the language runtime is unavailable. Do not treat unrelated shell or build failures as a missing runtime or JDK.

## Test Performance Tracking (`test_performance_tracking`)

- Scope: application
- Level: 4
- Skippable: false
- Description: Test suite duration is measured and monitored

Test performance tracking – Test suite duration is measured and tracked. Check: 1) CI outputs that show test timing (e.g., vitest --verbose, pytest --durations). 2) Test reports uploaded as artifacts. 3) Integration with test analytics platforms (BuildPulse, Datadog CI, GitHub Actions test reporting). 4) Config flags for test timing output in package.json scripts or CI workflows. Maven Surefire/Failsafe and Gradle reports qualify only when CI retains or analyzes them. Evidence that org monitors test performance, not just pass/fail.

## Flaky Test Detection (`flaky_test_detection`)

- Scope: application
- Level: 4
- Skippable: true
- Description: System identifies and tracks unstable tests

Flaky test detection – Check for proactive flaky test management. If `gh` or `glab` CLI is available and authenticated, run `gh pr list --state all --limit 10 --json statusCheckRollup` to detect duplicate check names (indicates retries/flakiness). Also check for: 1) Test retry configuration (vitest-retry, pytest-rerunfailures, Gradle test-retry, Develocity testRetry, or Maven Surefire rerunFailingTestsCount). 2) Flaky test tracking tools (BuildPulse, Develocity). 3) CI quarantine/skip mechanisms. 4) Test stability metrics. Skip if `gh`/`glab` CLI is not available or not authenticated and no other flaky test detection evidence exists.

## Test Coverage Thresholds (`test_coverage_thresholds`)

- Scope: application
- Level: 2
- Skippable: false
- Description: Minimum coverage enforced in CI

Test coverage thresholds – Minimum coverage percentages are enforced. Common approaches: vitest.config.* coverage thresholds, jest.config.* coverageThreshold, pytest --cov-fail-under, Maven jacoco:check, Gradle JaCoCo violationRules/verification tasks, Kotlin Kover verification, Codecov/Coveralls with PR status checks blocking on coverage, or SonarQube/SonarCloud quality gates. Other CI gates or tools that enforce minimum coverage also satisfy this criterion. Agents must know they have to maintain coverage, not just that it is tracked.

## Test File Naming Conventions (`test_naming_conventions`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Consistent test file naming enforcement

Test naming conventions – Check for consistent test file naming enforcement in any language. PASS if ANY ONE of the following exists: 1) JS/TS: Vitest testMatch/testRegex, Vitest include patterns, or Mocha test directory config. 2) Python: pytest naming conventions in pytest.ini or pyproject.toml (test_*.py pattern). 3) Go: *_test.go convention (built-in, check tests exist following pattern). 4) Java: Maven/Gradle test source directories with naming patterns. 5) Any test framework configured with explicit naming patterns. 6) Test naming conventions documented in AGENTS.md or CONTRIBUTING.md.

## Test Isolation (`test_isolation`)

- Scope: application
- Level: 4
- Skippable: false
- Description: Tests are configured for isolated/parallel execution

Test isolation – Check for test isolation enforcement in any language. PASS if ANY ONE of the following exists: 1) JS/TS: Vitest parallelization (not --runInBand), Vitest threads, or test sharding configured. 2) Python: pytest-xdist for parallel execution. 3) Go: `go test -parallel` or `t.Parallel()` usage. 4) Java: JUnit parallel execution config, or Maven/Gradle parallel test forks. 5) Database isolation patterns (transactions, test databases, factories, testcontainers). 6) Test randomization enabled (--randomize, pytest-randomly). 7) Any test framework configured for parallel or isolated execution.

## Interactive QA Exists (`interactive_qa_exists`)

- Scope: application
- Level: 2
- Skippable: false
- Description: A documented, agent-followable path to interactively QA the application exists

Interactive QA documented – A concrete, agent-followable path to bring the application to an interactive state and exercise it end-to-end must be documented, regardless of app type (web/browser UI, TUI/CLI, backend/API server, mobile app, desktop app, batch/worker). This criterion is documentation-only; do NOT actually run anything. Look for the QA/run path in AGENTS.md, README, CONTRIBUTING, package.json/Makefile/justfile scripts, skills (SKILL.md), docker-compose, .env.example, or e2e/QA harnesses (Playwright/Cypress for web, a TUI test harness for CLIs, curl/httpie or an OpenAPI/health endpoint for APIs, a simulator/emulator flow for mobile). PASS the application only when the documented path is complete enough for an agent to follow end-to-end: it covers installing/standing up required dependencies and services, handling any auth/login gate (documented test credentials or bypass/mock), launching the app, and driving at least one meaningful interaction (load a page and click, run a command and read output, hit an endpoint and get a 2xx, etc.). FAIL if there is no documented path, or the path omits dependencies, auth handling, or the drive step. This is a repository-wide expectation: the criterion is only fully satisfied when EVERY application in the repo passes.

## Interactive QA Runnable (`interactive_qa_runnable`)

- Scope: application
- Level: 3
- Skippable: false
- Description: An agent can actually bring the application up and interactively QA it end-to-end

Interactive QA runnable – Building on the documented QA path (see interactive_qa_exists), an agent must be able to ACTUALLY run the application and interactively exercise it end-to-end, regardless of app type (web/browser UI, TUI/CLI, backend/API server, mobile app, desktop app, batch/worker). Step 1 (attempt): follow the documented path to bring the app to an interactive state – install deps, stand up required local services, load env vars, launch the app, and drive at least one meaningful interaction (load a page and click, run a command and read output, hit an endpoint and get a 2xx, etc.). Step 2 (blockers): FAIL the application if the attempt cannot reach an interactive state – e.g. required dependencies/services are neither stood up nor mockable from documented steps, there is an auth/login gate with no documented test credentials or bypass/mock, or there is no documented or reasonably inferable way to run and exercise it. If actually running is not feasible in the evaluation environment, fall back to verifying that a concrete, complete, agent-followable interactive QA path exists (dependencies, auth handling, and the drive step are all covered); otherwise FAIL. Count an application as passing only when its interactive QA path is confirmed runnable (or fully documented on fallback). This is a repository-wide expectation: the criterion is only fully satisfied when EVERY application in the repo passes.

# Documentation

## AGENTS.md File (`agents_md`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Repository has an AGENTS.md file with instructions for autonomous agents

AGENTS.md exists at repo root – Check for AGENTS.md in the repository root. It should document essentials for autonomous agents, including setup, build, test, development workflow, and project-specific conventions. Examples include npm/bun/yarn scripts for TS/JS, pip/venv/poetry for Python, and Maven/Gradle wrapper commands plus the required JDK for Java. Verify the file is not empty (>100 characters). See https://docs.factory.ai/factory-docs/agents-md for reference.

## README File (`readme`)

- Scope: repository
- Level: 1
- Skippable: false
- Description: Repository has a README with basic information

README.md exists at repo root with setup/usage instructions.

## Automated Documentation Generation (`automated_doc_generation`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: System automatically generates or updates technical documentation

Automated documentation generation – Tools/workflows that create or update docs. Examples: Swagger/OpenAPI, JSDoc, Sphinx, Javadoc/Dokka, Antora, Maven Site, architecture diagram generators, droid exec creating docs, changelog generators, or README updaters. Must show configured generation or publishing, not only static docs.

## Skills Configuration (`skills`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Repository has skills defined following the Claude skills standard

Skills configured – Check for skills directories (common locations: `.factory/skills/`, `.skills/`, `.claude/skills/`, walk up to git root). Each skill should be in `{skill-name}/SKILL.md` format with either YAML frontmatter containing at minimum `name` and `description`, or table format (`| name | description |`). Verify at least one valid skill exists with non-empty prompt content. See https://code.claude.com/docs/en/skills for the open standard reference.

## Documentation Freshness (`documentation_freshness`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Documentation is kept up-to-date with code changes

Documentation freshness – Run `git log --since="180 days ago" --name-only -- README.md AGENTS.md CONTRIBUTING.md | grep -E "\.(md)$" | head -1`. PASS if at least one of README.md, AGENTS.md, or CONTRIBUTING.md was modified in the last 180 days. This is a simple binary check: key docs updated recently = pass.

## API Schema Docs (`api_schema_docs`)

- Scope: application
- Level: 3
- Skippable: true
- Description: OpenAPI or GraphQL schema for APIs

API schema docs – OpenAPI/Swagger specification or GraphQL schema exists for service APIs. Search recursively for files matching patterns: **/openapi.{json,yaml,yml}, **/swagger.{json,yaml,yml}, **/*.openapi.{json,yaml}, **/*.swagger.{json,yaml}, **/schema.graphql, **/*.graphql, **/*.gql. PASS if any valid API schema file is found anywhere in the repository. Skip for non-API apps (e.g., libraries, CLI tools without HTTP APIs).

## Service Architecture Documented (`service_flow_documented`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Architecture diagrams and service dependencies are documented

Service architecture documented – Check for: 1) Architecture diagram files (*.mermaid, *.puml, *.plantuml, docs/architecture*, docs/diagrams*). 2) Service dependency documentation showing external services, APIs, or databases the application calls. 3) Images in README/docs with names containing "architecture", "flow", "diagram", "sequence". PASS if any architecture diagrams OR service dependency documentation exists.

## AGENTS.md Freshness Validation (`agents_md_validation`)

- Scope: repository
- Level: 4
- Skippable: false
- Description: Automation validates AGENTS.md stays consistent with code

AGENTS.md validation – Check for automation that validates AGENTS.md stays consistent with code. Look for: 1) CI job that checks AGENTS.md commands still work. 2) Automated AGENTS.md generation/update (droid that updates it). 3) Pre-commit hook validating AGENTS.md commands. 4) Documentation testing (running commands from docs). 5) Link checker for AGENTS.md references. PASS if any validation of AGENTS.md accuracy exists. PREREQUISITE: agents_md must pass.

# Development Environment

## Dev Container (`devcontainer`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Project has a development container configuration

Dev container configured – .devcontainer/devcontainer.json with Node.js & TS extensions (TS) or Python image with pip/poetry (Py)

## Environment Template (`env_template`)

- Scope: repository
- Level: 1
- Skippable: false
- Description: .env.example or documented environment variables

Environment template – .env.example file exists or environment variables are documented in README/AGENTS.md. Without knowing required env vars, agents cannot run the application locally. Absolute blocker.

## Local Services Setup (`local_services_setup`)

- Scope: repository
- Level: 2
- Skippable: true
- Description: docker-compose or docs for local dependencies

Local services setup – docker-compose.yml for local dependencies (Postgres, Redis, etc.) or clear documentation on how to run them. Agents need these services to run integration tests and develop features. Skip for apps without external service dependencies.

## Database Schema (`database_schema`)

- Scope: application
- Level: 2
- Skippable: true
- Description: Schema definition files for databases

Database schema – Schema definition files exist for databases (Prisma schema, TypeORM entities, SQLAlchemy models, raw SQL schemas). Agents need to understand the data model to make correct changes. Skip for apps without databases.

## Devcontainer Runnable (`devcontainer_runnable`)

- Scope: repository
- Level: 3
- Skippable: true
- Description: Devcontainer builds and runs successfully

Devcontainer runnable – The devcontainer can be built and run successfully using the devcontainer CLI or VS Code. Validates that the containerized development environment actually works, not just that config files exist. Skip if devcontainer CLI is not installed.

# Debugging & Observability

## Structured Logging (`structured_logging`)

- Scope: application
- Level: 2
- Skippable: false
- Description: Project uses structured logging for better observability

Structured logging – Check for logging library in dependencies: TS/JS (winston, pino, bunyan, log4js in package.json), Python (structlog, loguru, python-json-logger in requirements/pyproject.toml), or custom logger module (src/logger.*, lib/logging.*). PASS if any logging library is installed OR a dedicated logger module exists.

## Distributed Tracing (`distributed_tracing`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Application implements request tracing

Check for trace ID or request ID propagation through the application (OpenTelemetry, X-Request-ID headers, Micrometer Tracing, Spring Cloud Sleuth, etc.) that allows following a request through the system.

## Metrics Collection (`metrics_collection`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Engineering telemetry for performance monitoring

Check for metrics/telemetry instrumentation (Datadog, Axiom, Prometheus, New Relic, CloudWatch, Micrometer, Spring Boot Actuator metrics, etc.) for understanding application performance.

## Code Quality Metrics Dashboard (`code_quality_metrics`)

- Scope: application
- Level: 4
- Skippable: true
- Description: Coverage, complexity, and maintainability metrics are monitored

Code quality metrics tracked – Coverage, complexity, and maintainability metrics are monitored. If `gh` or `glab` CLI is available and authenticated, first check admin access: GitHub: `gh api repos/{owner}/{repo} --jq '.permissions.admin'`, GitLab: `glab api projects/{id} --jq '.permissions.project_access.access_level'` (need >= 40). If no admin/maintainer access, skip the code-scanning API check but still check for other approaches. Code scanning check: run `gh api /repos/{owner}/{repo}/code-scanning/analyses`; 403 "Code Security must be enabled" = FAIL, 200 with array = PASS. Also check: coverage bots in PR comments (run `gh pr list --state merged --limit 10 --json comments` and search for "coverage", "codecov", "coveralls"), coverage configuration (grep for "--coverage" in package.json test scripts, or check vite.config.* or vitest.config.* coverage settings), SonarQube/SonarCloud (provides coverage, maintainability, reliability metrics with quality gates; strong evidence if sonar.qualitygate.wait=true in CI). For Java, also check JaCoCo coverage, PMD complexity rules, PMD/SpotBugs maintainability reports, and Develocity dashboards configured with code-quality signals. Other code quality platforms or CI checks that track these metrics also satisfy this criterion. PASS if ANY method found. Skip if no evidence found and `gh`/`glab` CLI is not available, not authenticated, or lacks admin/maintainer access.

## Error Tracking Contextualized (`error_tracking_contextualized`)

- Scope: application
- Level: 2
- Skippable: false
- Description: Sentry/Bugsnag with source maps and breadcrumbs

Error tracking contextualized – Sentry, Bugsnag, or Rollbar is configured with source maps, breadcrumbs, and user context. Agents can trace production errors back to specific code paths with full stack traces.

## Alerting Configured (`alerting_configured`)

- Scope: application
- Level: 3
- Skippable: false
- Description: PagerDuty/OpsGenie or alert rules defined

Alerting configured – PagerDuty, OpsGenie, or custom alerting rules are defined. The system actively notifies when things go wrong rather than waiting for someone to notice. Prerequisite for incident response.

## Runbooks Documented (`runbooks_documented`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Incident response playbooks exist

Runbooks documented – Look for external pointers to runbooks/playbooks (links to Notion, Confluence, internal wiki, or dedicated runbooks/ directory). Check README, AGENTS.md, or docs/ for references to incident response procedures. PASS if any documentation points to runbooks, even if hosted externally.

## Deployment Observability (`deployment_observability`)

- Scope: application
- Level: 4
- Skippable: false
- Description: Can see deploy impact in real-time

Deployment observability – Look for pointers to monitoring dashboards (Datadog, Grafana, New Relic links in docs or code comments). Check for deploy notification integrations (Slack webhooks, deployment annotations in monitoring). PASS if documentation references where to check deploy impact, even if dashboards are hosted externally.

## Health Checks (`health_checks`)

- Scope: application
- Level: 3
- Skippable: true
- Description: Health check endpoints and liveness probes configured

Health checks – Check for health endpoints and liveness/readiness probes. Look for: 1) `/health`, `/healthz`, `/ready`, or `/live` routes. 2) Kubernetes probes. 3) Health libraries such as terminus, lightship, django-health-check, or Spring Boot Actuator health groups/endpoints. 4) Docker HEALTHCHECK. 5) Load balancer checks. PASS if any mechanism is implemented. Skip for non-deployed services such as libraries or CLI tools.

## Circuit Breakers (`circuit_breakers`)

- Scope: application
- Level: 4
- Skippable: true
- Description: Circuit breaker pattern implemented for resilience

Circuit breakers – Check for circuit breaker pattern implementation. Look for: 1) Circuit breaker libraries (opossum, cockatiel for Node.js, resilience4j for Java, polly for .NET, tenacity for Python). 2) Service mesh with circuit breaking (Istio, Linkerd configuration). 3) Custom circuit breaker implementation (grep for 'circuit', 'breaker', 'fallback' patterns). 4) Retry with exponential backoff configuration. PASS if circuit breaker or resilience pattern is implemented for external calls. Skip for apps without external service dependencies (e.g., standalone tools, libraries).

## Profiling Instrumentation (`profiling_instrumentation`)

- Scope: application
- Level: 4
- Skippable: true
- Description: Performance profiling infrastructure configured

Profiling instrumentation – Check for performance profiling infrastructure. Look for: 1) APM tools such as Datadog, New Relic, or Dynatrace. 2) Continuous profiling such as Pyroscope, Parca, or Google Cloud Profiler. 3) Node.js clinic.js/0x. 4) Java Flight Recorder (JFR), async-profiler, or configured Java APM agents. 5) Memory profiling or flame graph generation. PASS if profiling is configured for production or development. Skip where profiling is not meaningful.

# Security

## Branch Protection (`branch_protection`)

- Scope: repository
- Level: 2
- Skippable: true
- Description: Repository has branch protection rules

Branch protection rules enforced – If `gh` or `glab` CLI is available and authenticated, first check admin access: GitHub: `gh api repos/{owner}/{repo} --jq '.permissions.admin'`, GitLab: `glab api projects/{id} --jq '.permissions.project_access.access_level'` (need >= 40). If no admin/maintainer access, skip this criterion. If access confirmed, check in order: 1) Modern rulesets: run `gh api repos/{owner}/{repo}/rulesets` and look for active rulesets targeting main/dev branches. If found, inspect ruleset details with `gh api repos/{owner}/{repo}/rulesets/{id}` to verify PR review requirements and direct push prevention. 2) Legacy branch protection (only if rulesets returns empty []): run `gh api repos/{owner}/{repo}/branches/main/protection` and `gh api repos/{owner}/{repo}/branches/dev/protection`. If both methods return 404/empty, branch protection is not configured. Skip if `gh`/`glab` CLI is not available, not authenticated, or lacks admin/maintainer access.

## Secret Scanning (`secret_scanning`)

- Scope: repository
- Level: 3
- Skippable: true
- Description: Repository scans for accidentally committed secrets

Secret scanning configured – Repository scans for committed secrets. If `gh` or `glab` CLI is available and authenticated, first check admin access: GitHub: `gh api repos/{owner}/{repo} --jq '.permissions.admin'`, GitLab: `glab api projects/{id} --jq '.permissions.project_access.access_level'` (need >= 40). If no admin/maintainer access, skip the native secret scanning API check but still check for other approaches. Native check: run `gh api /repos/{owner}/{repo}/secret-scanning/alerts`; 404 with "disabled" message = FAIL (feature not enabled), 200 with array = PASS. Also check: GitHub Actions running gitleaks, trufflehog, or detect-secrets, pre-commit hooks with secret scanning, SonarQube/SonarCloud with security hotspots enabled (verify it is not explicitly disabled in sonar properties). Other secret detection tools or CI checks also satisfy this criterion. Skip if no evidence found and `gh`/`glab` CLI is not available, not authenticated, or lacks admin/maintainer access.

## CODEOWNERS File (`codeowners`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Repository has a CODEOWNERS file to assign ownership

CODEOWNERS file exists – in root or .github/ directory with valid team assignments

## Automated Security Review Generation (`automated_security_review`)

- Scope: repository
- Level: 2
- Skippable: true
- Description: System automatically generates security review reports or assessments

Automated security review generation – System automatically generates security review reports or assessments. If `gh` or `glab` CLI is available and authenticated, first check admin access: GitHub: `gh api repos/{owner}/{repo} --jq '.permissions.admin'`, GitLab: `glab api projects/{id} --jq '.permissions.project_access.access_level'` (need >= 40). If no admin/maintainer access, skip the code-scanning API check but still check for other approaches. Code scanning check: run `gh api /repos/{owner}/{repo}/code-scanning/alerts` for SAST tools (Semgrep, CodeQL, Snyk); 403 "Code Security must be enabled" = FAIL, 200 with results = PASS. Also look for: dependency audit reports in PR comments (Snyk, Dependabot), container scan summaries, or droid exec security assessments. Must generate readable reports, not just pass/fail status. Skip if no evidence found and `gh`/`glab` CLI is not available, not authenticated, or lacks admin/maintainer access.

## Dependency Update Automation (`dependency_update_automation`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Dependabot or Renovate configured

Dependency update automation – Dependabot, Renovate, or similar is configured and creating PRs for dependency updates. Keeps dependencies current automatically, reducing security vulnerability window.

## Gitignore Comprehensive (`gitignore_comprehensive`)

- Scope: repository
- Level: 1
- Skippable: false
- Description: .gitignore excludes secrets and build artifacts

Gitignore comprehensive – .gitignore properly excludes .env files (not .env.example), node_modules, build artifacts (including target/, build/, .gradle/, and *.class for Java), IDE configs (.idea, .vscode), and OS files (.DS_Store). Prevents agents from accidentally committing secrets or generated files.

## DAST Scanning (`dast_scanning`)

- Scope: application
- Level: 4
- Skippable: true
- Description: Dynamic Application Security Testing runs against the application

DAST scanning – Check for Dynamic Application Security Testing (DAST) in CI/CD. Look for: 1) OWASP ZAP configured in CI workflows (zap-scan action, zap-baseline). 2) Burp Suite Enterprise or Burp CI integration. 3) Nuclei scanner configured. 4) Other DAST tools (Acunetix, Netsparker, StackHawk). 5) Custom security test suites that hit running endpoints. PASS if any DAST tool runs against a staging/test environment in CI. This is distinct from SAST (static analysis) - DAST tests the running application. Skip for apps that are not deployed as web services (e.g., libraries, CLI tools, scripts).

## PII Handling (`pii_handling`)

- Scope: application
- Level: 3
- Skippable: true
- Description: PII detection and handling tooling configured

PII handling – Check for PII detection and handling tooling. Look for: 1) Data classification tools (Microsoft Presidio, AWS Macie integration, Google DLP). 2) PII detection in CI (detect-secrets with PII patterns, custom regex scanners). 3) Data masking libraries in dependencies (faker for test data, masking utilities). 4) Documentation of PII handling in AGENTS.md, privacy policy references, or data-handling docs. PASS if any PII-aware tooling or documented handling procedures exist. Skip for apps that do not process personal/user data (e.g., internal tools, infrastructure, developer utilities).

## Privacy Compliance (`privacy_compliance`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: GDPR/CCPA compliance infrastructure configured

Privacy compliance – Check for privacy compliance infrastructure. Look for: 1) Consent management SDK/library (OneTrust, Cookiebot, custom consent banner). 2) Data retention policies documented. 3) GDPR/CCPA request handling code or documentation (data export, deletion endpoints). 4) Privacy-by-design patterns (data minimization configs, anonymization utilities). 5) Cookie/tracking consent implementation. PASS if evidence of privacy compliance infrastructure exists. Skip for apps without end-user data collection (e.g., internal tools, libraries, infrastructure).

## Secrets Management (`secrets_management`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Secure secrets management infrastructure configured

Secrets management – Check for secure secrets management infrastructure. Look for: 1) Cloud secrets manager integration (AWS Secrets Manager, GCP Secret Manager, Azure Key Vault, HashiCorp Vault) in code or config. 2) Environment variable documentation pointing to secrets manager. 3) GitHub Actions secrets usage (secrets.* references without hardcoded values). 4) SOPS, age, or similar encrypted secrets in repo. 5) .env files properly gitignored with .env.example template. FAIL if secrets appear hardcoded or no secrets management pattern is evident.

## Sensitive Data Log Scrubbing (`log_scrubbing`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Log sanitization/scrubbing mechanisms configured

Log scrubbing – Check for log sanitization/scrubbing mechanisms. Look for: 1) Logging redaction support (pino redact, winston filtering, structlog processors, Logback masking converters/turbo filters, Log4j2 rewrite policies/layouts, or Spring Boot structured logging filters). 2) Custom utilities matching 'redact', 'sanitize', or 'mask'. 3) Log scrubbing documentation. 4) PII filtering patterns. PASS if a mechanism is configured or documented.

## Minimum Dependency Release Age (`min_release_age`)

- Scope: repository
- Level: 3
- Skippable: false
- Description: Dependencies are not adopted immediately after release, mitigating supply chain attacks

Minimum dependency release age – Check for policies or tooling that enforce a minimum waiting period before adopting new dependency releases. Look for: 1) Renovate configured with `minimumReleaseAge` or `stabilityDays` (or an equivalent delay gate). 2) A documented dependency-update policy that explicitly requires waiting N days before merging version bumps. 3) Custom CI checks that verify the target release date is at least N days old. PASS only if there is an explicit delay (not just centralized updates or signature/provenance verification).

# Task Discovery

## Issue Templates (`issue_templates`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Structured issue templates exist

Issue templates – .github/ISSUE_TEMPLATE/ (GitHub) or .gitlab/issue_templates/ (GitLab) directory exists with structured templates for bugs, features, etc. Teaches agents what information to provide when creating issues.

## Issue Labeling System (`issue_labeling_system`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Consistent priority/type/area labels

Issue labeling system – Consistent labels exist for priority (P0-P3 or critical/high/medium/low), type (bug, feature, chore), and area (frontend, backend, infra). Enables agents to filter and prioritize work programmatically.

## Backlog Health (`backlog_health`)

- Scope: repository
- Level: 4
- Skippable: true
- Description: Issues have clear titles and recent activity

Backlog health – Issues have clear titles and recent activity. If `gh` or `glab` CLI is available and authenticated, run `gh issue list --state open --limit 50 --json title,createdAt,labels`. Count issues with: 1) titles > 10 characters, 2) at least one label. PASS if >70% of open issues have both a descriptive title (>10 chars) AND at least one label. Also check `gh issue list --state open --json createdAt` - FAIL if >50% of issues are older than 365 days with no recent comments. Skip if `gh`/`glab` CLI is not available or not authenticated.

## PR Templates (`pr_templates`)

- Scope: repository
- Level: 2
- Skippable: false
- Description: Pull request templates exist

PR templates – .github/pull_request_template.md (GitHub) or merge request templates (GitLab) exist with sections for description, testing done, and relevant context. Ensures agent PRs include necessary information for reviewers.

# Product & Experimentation

## Product Analytics Instrumentation (`product_analytics_instrumentation`)

- Scope: application
- Level: 3
- Skippable: false
- Description: Mixpanel/Amplitude/PostHog instrumented

Product analytics instrumentation – Mixpanel, Amplitude, PostHog, Heap, or GA4 is instrumented in the application. Agents can see whether features are actually used and measure the impact of their changes on user behavior.

## Error to Insight Pipeline (`error_to_insight_pipeline`)

- Scope: application
- Level: 5
- Skippable: false
- Description: Errors flow from tracking to actionable issues

Error to insight pipeline – Check for Sentry-GitHub/GitLab integration: search for sentry.io webhook in .github/workflows or repo settings, OR Sentry issue linking config (SENTRY_ORG, SENTRY_PROJECT in env). Also check for error-to-issue automation: GitHub Actions that create issues from errors, or PagerDuty/OpsGenie integrations with issue creation. PASS if any error tracking tool has issue creation integration configured.
