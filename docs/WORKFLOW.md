# Branches and reviews

`main` contains merged code. Develop each feature on a separate branch and open a GitHub PR into `main`.

| Branch | Files | Validation | Status |
|---|---|---|---|
| feature/domain | Domain.kt, DomainTest.kt | 5 domain tests | PR #1 merged |
| feature/persistence | Repository.kt, RepositoryTest.kt | 8 tests including 3 repository tests | PR #2 merged |
| feature/cli | Main.kt, CliTest.kt | 10 tests, standalone launcher help | PR #3 merged |
| feature/quality | CI, README, docs, cache ignore rule | Full build, Detekt, JaCoCo | PR #4 merged |

Use commit prefixes such as `feat:`, `fix:`, `build:` and `docs:`. The initial `674eeeb` commit contains the Wrapper, pinned dependencies, lockfiles and quality-tool configuration. Subsequent feature commits add only the relevant source and tests; `git log --graph --oneline --all` shows the feature and merge commits.

Start each branch from the updated `main` after the preceding PR merges. Run the relevant tests and `./gradlew build` before merging. Use Create a merge commit to keep a merge node for each PR. Preserve the four feature branches for the assignment.

The fourth PR originally added an Ubuntu/Java 17 build and passed its checks as `68f9829`. Earlier PRs used local checks because this workflow was not yet installed.

The subsequent course-alignment PRs all passed remote checks and were merged in order: [#5](https://github.com/yangyawen-nuist/Project-booking/pull/5) adds the Java 17/21 matrix, cache and coverage floor; [#6](https://github.com/yangyawen-nuist/Project-booking/pull/6) adds the multi-stage container; [#7](https://github.com/yangyawen-nuist/Project-booking/pull/7) adds tag-triggered GHCR publication; [#8](https://github.com/yangyawen-nuist/Project-booking/pull/8) updates the README. Both `Java 17` and `Java 21` jobs must pass before merging future changes. Reports are uploaded separately for each JVM. Only release-tag pushes enable image publication after the matrix succeeds.

The submission retains both dependency lockfiles. Its application and Gradle distribution versions are 1.1.0, with a new annotated v1.1.0 tag created only after the merged main build succeeds. Existing v1.0.0/v1.0.1 tags and all historical commits are preserved. Local preparation commits identify Codex as author; owner merges do not claim independent peer approval.

After the check first appears, configure a `main` protection rule to require the successful build check and disallow force pushes. Add a peer approval requirement if the course requires a classmate's review; the owner cannot approve their own PR. Protection rules and peer approval are not yet configured.
