# Lab Booking

[![build](https://github.com/yangyawen-nuist/Project-booking/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/yangyawen-nuist/Project-booking/actions/workflows/build.yml?query=branch%3Amain)

Kotlin command-line application for laboratory equipment reservations.

Submission version: **1.1.0**. [Repository](https://github.com/yangyawen-nuist/Project-booking) · [Final Git tag v1.1.0](https://github.com/yangyawen-nuist/Project-booking/tree/v1.1.0) · [Build runs](https://github.com/yangyawen-nuist/Project-booking/actions/workflows/build.yml). The annotated tag identifies the complete submission; earlier v1.0.0/v1.0.1 tags are preserved.

## Overview

Register equipment, reserve time slots, list reservations and cancel them by ID. `Repository` saves equipment and bookings in `data/bookings.json`, so separate command invocations share the same data.

## Requirements and quick start

Install JDK 17. `build.gradle.kts` specifies `jvmToolchain(17)`. The committed Wrapper starts Gradle 8.10.2 without a separate Gradle installation. The first build needs access to the Gradle distribution server, Maven Central and the Gradle Plugin Portal.

```bash
git clone https://github.com/yangyawen-nuist/Project-booking.git
cd Project-booking
./gradlew build
./gradlew run --args="--help"
./gradlew run --args='equipment-add --id microscope --name Microscope'
./gradlew run --args='reserve --equipment microscope --user Alice --start 2026-12-01T09:00 --end 2026-12-01T10:00'
./gradlew run --args='bookings --equipment microscope'
./gradlew run --args='cancel --id <reservation-uuid>'
```

On Windows PowerShell, use `.\gradlew.bat` instead of `./gradlew`. The `check` task runs tests and Detekt; `test` is finalized by `jacocoTestReport` in `build.gradle.kts`.

To generate standalone launch scripts:

```bash
./gradlew installDist
./build/install/lab-booking/bin/lab-booking equipment-list
./build/install/lab-booking/bin/lab-booking --data ./data/demo.json equipment-list
```

The Windows launcher is `build\install\lab-booking\bin\lab-booking.bat`. Distribution archives are generated in `build/distributions/`. Java 17 is required to run them. Output uses UTF-8; older Windows terminals may need `chcp 65001`.

## Commands and configuration

| Command | Arguments | Purpose |
|---|---|---|
| equipment-add | --id, --name | Register equipment with a unique ID |
| equipment-list | None | List equipment by ID |
| reserve | --equipment, --user, --start, --end | Create a reservation and print its UUID |
| bookings | Optional --equipment | List reservations by time |
| cancel | --id | Cancel a reservation |

The inherited `--data PATH` option in `LabCommand` selects the JSON file and can appear before or after the subcommand. The default is `data/bookings.json`. Use `--help` for usage. Exit codes are 0 for success, 1 for business or storage errors, 2 for parsing errors, and 3 for unexpected internal errors. `commandLine()` writes errors to standard error.

`Domain.kt` parses local date-times such as `2026-12-01T09:00` with `LocalDateTime.parse`. There is no time-zone conversion or check against the current time, so historical reservations are allowed. Intervals are `[start,end)`: `insert` uses `<=` comparisons, allowing 09:00-10:00 followed by 10:00-11:00. Equipment IDs contain 1-32 ASCII letters, digits, underscores or hyphens. Equipment names contain 1-100 characters and user names 1-80 characters; neither may be blank.

## Architecture and data structures

Argument parsing uses picocli as an implementation detail. Each command calls `Repository.transaction`, which loads data and passes a `BookingService` to the command. `DomainTest` constructs `BookingService(State(...))` directly without starting a CLI or creating files.

Equipment is indexed by ID; each device's bookings use a `TreeMap` to check the neighboring intervals for overlaps.

`Repository` uses a `FileChannel` lock across reading, validation and writing to serialize CLI processes using the same data file. Saving writes a temporary file and replaces the JSON with `ATOMIC_MOVE`; failed business actions do not write. These existing storage safeguards are retained for data safety.

This implementation targets a small, single-machine laboratory. `Cancel` only requires an ID; anyone who knows it can cancel that reservation. There is no authentication, administrator role or network interface. `LocalDateTime` does not resolve daylight-saving changes. Concurrent calls from multiple threads inside one JVM have not been tested.

## Tests and code quality

```bash
./gradlew test
./gradlew jacocoTestReport
./gradlew detekt
./gradlew clean build
```

| Report | Generated path |
|---|---|
| JUnit | build/reports/tests/test/index.html |
| JaCoCo HTML | build/reports/jacoco/test/html/index.html |
| JaCoCo XML | build/reports/jacoco/test/jacocoTestReport.xml |
| Detekt | build/reports/detekt/detekt.html |

Local verification of version 1.1.0 passes all 10 tests on Java 17 and 21: 5 in `DomainTest`, 3 in `RepositoryTest`, and 2 in `CliTest`. JaCoCo reports 137/157 covered lines (87.26%) and 51/54 covered branches (94.44%). Detekt reports 0 unresolved findings. See [VALIDATION.md](docs/VALIDATION.md) for historical measurements. `build` also checks a minimum line coverage of 87.26%, without excluding application files. Detekt is the chosen static-analysis tool for the submission; its particular implementation is an optional choice within the course's code-quality requirement.

Tests exercise adjacent and overlapping slots, cancellation, snapshot rebuilding, invalid input, transaction rollback, corrupt JSON and command parsing. No files are excluded from JaCoCo in `build.gradle.kts`.

Direct versions are explicit in `build.gradle.kts`, including picocli 4.7.6 and JUnit 5.11.3. The Wrapper properties fix Gradle 8.10.2 and its distribution SHA-256.

The submission requirements also require locked dependencies. `gradle.lockfile` locks resolved project dependencies, and `buildscript-gradle.lockfile` locks the buildscript classpath. Both files and their locking configuration are restored from v1.0.1. Normal builds use the committed locks; update them deliberately with `./gradlew build --write-locks` only when changing dependencies, and review the resulting diff.

`config/detekt.yml` disables `MagicNumber` for inline limits such as 32, 80 and 100 in `Domain.kt`, and exit codes 1 and 3 in `Main.kt`. Only the process entry point suppresses `SpreadOperator`: picocli's Java vararg interface requires `execute(*args)`, copying a small argument array once. The project has no Detekt baseline.

## Development workflow

This repository uses `main` and four feature branches. [PR #1](https://github.com/yangyawen-nuist/Project-booking/pull/1) added the domain layer, [PR #2](https://github.com/yangyawen-nuist/Project-booking/pull/2) added persistence, and [PR #3](https://github.com/yangyawen-nuist/Project-booking/pull/3) added the CLI. [PR #4](https://github.com/yangyawen-nuist/Project-booking/pull/4) added CI and documentation. All four are merged. The [PR check](https://github.com/yangyawen-nuist/Project-booking/actions/runs/45942560381) and [main build](https://github.com/yangyawen-nuist/Project-booking/actions/runs/45942936968) both passed. See [WORKFLOW.md](docs/WORKFLOW.md) and [PR_GUIDE.md](docs/PR_GUIDE.md).

The course-alignment changes were merged through [PR #5 (matrix and cache)](https://github.com/yangyawen-nuist/Project-booking/pull/5), [PR #6 (container)](https://github.com/yangyawen-nuist/Project-booking/pull/6), [PR #7 (registry)](https://github.com/yangyawen-nuist/Project-booking/pull/7), and [PR #8 (README)](https://github.com/yangyawen-nuist/Project-booking/pull/8), each with successful remote checks. Dependency locking is retained according to the final submission requirements. See [COURSE_ALIGNMENT.md](docs/COURSE_ALIGNMENT.md) for the course mapping and preparation history. The owner merged these PRs with assistant support; independent peer review is not claimed.

## Continuous integration (L05)

The build workflow runs a Java 17/21 matrix on pushes and pull requests. Compilation targets Java 17; `-PtestJavaVersion` selects the actual test JVM in each job. `gradle/actions/setup-gradle` manages the dependency cache (enabled with `cache-disabled: false`); `cache: gradle` is a `setup-java` input and is intentionally not passed to `setup-gradle`. Cache reuse requires a later run with a compatible cache and is not guaranteed on the first run. Cache restore messages are distinct from Gradle task outputs such as `FROM-CACHE`.

Each job uploads a separate `quality-reports-java-17` or `quality-reports-java-21` artifact. The badge above tracks remote `main`; it will verify the new configuration only after the changes reach that branch and its run completes.

## Container (L06)

`Dockerfile` uses a Gradle/JDK 17 build stage and an Eclipse Temurin 17 JRE runtime stage. Only the `installDist` output is copied to the runtime image. The launcher keeps `-Dfile.encoding=UTF-8`; the runtime user is `booking` (UID/GID 10001), and `/app/data` is a volume. Build tools and source are absent from the final image.

```bash
docker build -t lab-booking:course .
docker volume create lab-booking-data
docker run --rm -v lab-booking-data:/app/data lab-booking:course equipment-add --id microscope --name Microscope
docker run --rm -v lab-booking-data:/app/data lab-booking:course equipment-list
```

For a Linux bind mount, first give UID 10001 write access to the chosen directory:

```bash
mkdir -p data
sudo chown 10001:10001 data
docker run --rm -v "$(pwd)/data:/app/data" lab-booking:course equipment-list
```

On PowerShell, use `--mount "type=bind,source=$($PWD.Path)\data,target=/app/data"` after creating `data`; host permissions must allow the container user to write. A named volume avoids host-specific bind-mount ownership setup.

This is a CLI without an HTTP endpoint: validate command output, persisted JSON and exit codes rather than `curl`. The multi-stage design reduces the contents of the runtime image; actual size savings must be measured after a successful build. No Compose file is added: the single-process CLI does not satisfy L07's backend/web service orchestration requirement.

## Image registry (L08)

After the Java matrix succeeds, only a pushed stable version tag such as a future `v1.1.0` enables image publication. Branch pushes and pull requests do not publish. The workflow authenticates using `GITHUB_TOKEN` and writes three tags under `ghcr.io/yangyawen-nuist/project-booking`: the version, the version plus short commit SHA, and `latest`. The published digest is recorded in the workflow summary and `image-release-<version>` artifact. Existing tags, including `v1.0.1`, must not be moved or repushed to publish changed code.

After a real release, verify the image by removing the local tag, pulling again, and rerunning against the same data volume:

```bash
# Example for a future release; these commands are not a record of publication.
IMAGE=ghcr.io/yangyawen-nuist/project-booking:1.1.0
docker pull "$IMAGE"
docker run --rm -v lab-booking-data:/app/data "$IMAGE" equipment-list
docker image rm "$IMAGE"
docker pull "$IMAGE"
docker image inspect "$IMAGE" --format '{{json .RepoDigests}}'
docker run --rm -v lab-booking-data:/app/data "$IMAGE" equipment-list
```

Private packages require `docker login ghcr.io` with read access before pulling. This project supplies one image; it does not claim to meet Lab 8's two-image requirement. Publication, removal/pull validation and a real digest remain unverified until actually executed.

## Reflection

During this revision, the Java 17 toolchain exposed an important CI detail: changing `setup-java` alone would still let Gradle choose Java 17 for tests in both matrix jobs. The build now selects the test launcher explicitly while keeping Java 17 as the compilation target. The new configuration needs its own remote run; historical green checks cannot stand in for that evidence.

The next issue was `Repository.transaction`. Reading, applying business changes and saving were all nested inside the file lock because keeping the sequence together seemed easier to follow. Detekt reported excessive nesting and a lost exception cause. The repair moved the locked operations into `executeLocked` and passed the original exception into the new exception. The lock still covers the entire operation.

The standalone launcher exposed the third problem. UTF-8 source and JSON had seemed sufficient, but `equipment-list` displayed a non-ASCII equipment name incorrectly in Windows. The build configuration then added UTF-8 JVM options to both the application launcher and run tasks. After regenerating the launcher, the name displayed correctly. All 10 tests had already passed before that separate-process check found the problem.
