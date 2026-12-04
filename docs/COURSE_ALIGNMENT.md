# Course-alignment implementation notes

Base: `e99daa88fa7763093d2eef63423321190aaef729`, the supplied final package and remote main when inspected. Original commits and annotated tags are preserved. These notes describe project changes; the existing experiment reports are deferred until project acceptance.

## Scope

| Project choice | Course reference supplied by the user | Treatment |
|---|---|---|
| GitHub Flow, feature branches and PRs | L02 | Prepare one local feature branch per review topic; new remote PRs remain pending. |
| Gradle Wrapper 8.10.2 and standard build/run/test/clean/installDist tasks | L02; L03 | Retain the Wrapper and distribution tasks. |
| Kotlin and Kotlin DSL | L03 p.16 (Kotlin DSL optional); L02 p.16 uses Groovy DSL | Retain. The course uses Java; Kotlin shares the JVM and Gradle toolchain. |
| JUnit 5 and JaCoCo | L04, lecture material not supplied | Retain all 10 tests and enforce at least 87.26% line coverage. The L04 attribution needs confirmation against the actual lecture. |
| Java 17/21 matrix | L05 p.19 | Run tests with the selected JVM while compiling for Java 17. JDK 25 is outside the requested P0 matrix. |
| Gradle cache, separate report artifacts and README badge | L05 / Lab 5 | Use setup-gradle's cache and distinct matrix artifact names. A future remote run is needed to verify cache reuse and the new workflow. |
| Multi-stage image and JRE-only runtime | L06 | Build installDist, copy the distribution, run as non-root and mount /app/data. Verify CLI output instead of an HTTP endpoint. |
| Registry login, full image name, tags and digest | L08 | Release tags publish through GITHUB_TOKEN after both matrix jobs pass. One image does not satisfy the two-image lab requirement. |
| Compose | L07 | Omitted: there are no backend/web services or cross-service communication. |
| picocli and Jackson | Existing implementation details; no course requirement established | Retain existing dependencies; introduce no new application libraries. |
| Detekt | Optional extra | Retain and label as optional, without a baseline suppression file. |
| FileChannel lock, atomic replacement and TreeMap | Existing implementation details | Retain the storage and interval safeguards; describe briefly. |
| Dependency locking | Explicit final submission requirement supplied by the user | Restore project and buildscript locking and both original lockfiles. The final submission requirement takes precedence over the earlier course-alignment suggestion to remove them. |

Only page numbers explicitly provided in the reference prompt are used here. Other lecture page numbers have not been verified and must not be invented in the experiment report.

## Proposed PR order

The feature branches are prepared locally. They are not proof of a remote PR, review or merge. Publish and review in the following order, merging each predecessor before opening the next PR against main (or initially use the preceding branch as a stacked PR base).

| Local branch | Review topic | Course |
|---|---|---|
| feature/ci-matrix | Java 17/21 tests, Gradle cache, distinct artifacts and coverage floor | L04 (pending confirmation), L05 |
| feature/docker-multistage | Multi-stage non-root CLI image and Docker build context | L06 |
| feature/ghcr-release | Tag-triggered GHCR publication after both verification jobs | L08 |
| feature/course-readme | Main badge, usage, course correspondence and truthful validation boundaries | L02, L05, L06, L08 |
| feature/remove-dependency-locks | Remove the confirmed out-of-scope locking configuration | L02/L03 build simplification |
| feature/restore-dependency-locks | Restore locking to meet the subsequently supplied final submission requirements | Final submission item 2 |

The removal branch is a historical intermediate step, not the final submission state. The complete current project is on feature/restore-dependency-locks; do not submit the removal branch by itself.

No changes have been pushed, no new remote PRs have been created, and no new release tag has been created as part of local preparation. New preparation commits identify the assistant as Codex; old authors and timestamps are unchanged.

## Release boundary

Do not move or recreate v1.0.0 or v1.0.1. A future release may use v1.1.0 after project acceptance. The application currently keeps its original 1.0.0 CLI/distribution version; before releasing a new application version, update the Gradle version and CLI version together. Release image tags are taken from the new Git tag, not from the earlier documentation tag.

The release workflow records actual tags and the digest returned by the registry. Until publication and local remove/pull/run verification happen, no registry digest or successful container result is asserted. Docker size savings also require a measured comparison.
