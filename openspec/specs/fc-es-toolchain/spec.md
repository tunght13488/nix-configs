# fc-es-toolchain Specification

## Purpose

Provides the Fluent Commerce OMS backend toolchain — Java 8 JDK, Maven 3.6.3, Node.js and jq — on the user's PATH from the home-manager profile in every shell, so the project builds and its helper scripts run without a project devShell or direnv activation.

## Requirements

### Requirement: Java 8 JDK is on the user's PATH
The user profile SHALL provide a Java 8 JDK such that `java` resolves and reports a 1.8 version in any new shell of user `tung`.

#### Scenario: java reports a Java 8 version
- **WHEN** the user opens a new shell and runs `java -version`
- **THEN** the command exits successfully and reports a 1.8 JDK version

#### Scenario: java resolves outside the OMS project directory
- **WHEN** `command -v java` runs in a directory that is not the OMS project and has no direnv environment loaded
- **THEN** it prints a path from the user profile and exits successfully

### Requirement: Maven 3.6.3 runs on the Java 8 JDK
The user profile SHALL provide Maven 3.6.3 that runs on the same Java 8 JDK, so builds compiled with source and target 8 use the expected toolchain.

#### Scenario: mvn reports the pinned version and JDK
- **WHEN** the user runs `mvn -v` in a new shell
- **THEN** it reports Apache Maven 3.6.3 and a Java 1.8 runtime

#### Scenario: mvn resolves outside the OMS project directory
- **WHEN** `command -v mvn` runs in a directory with no direnv environment loaded
- **THEN** it prints a path from the user profile and exits successfully

### Requirement: Node.js is on the user's PATH
The user profile SHALL provide a Node.js runtime such that `node` resolves and reports a version in any new shell of user `tung`.

#### Scenario: node reports a version
- **WHEN** the user opens a new shell and runs `node --version`
- **THEN** the command exits successfully and prints a Node.js version string

#### Scenario: node resolves outside the OMS project directory
- **WHEN** `command -v node` runs in a directory with no direnv environment loaded
- **THEN** it prints a path from the user profile and exits successfully

### Requirement: jq is on the user's PATH
The user profile SHALL provide `jq` such that it resolves and reports a version in any new shell of user `tung`, so the OMS helper scripts that pipe JSON through `jq` run from any directory.

#### Scenario: jq reports a version
- **WHEN** the user opens a new shell and runs `jq --version`
- **THEN** the command exits successfully and prints a jq version string

#### Scenario: jq resolves outside the OMS project directory
- **WHEN** `command -v jq` runs in a directory with no direnv environment loaded
- **THEN** it prints a path from the user profile and exits successfully

### Requirement: JAVA_HOME points at the Java 8 JDK
The user session SHALL export `JAVA_HOME` pointing at the same Java 8 JDK that provides `java`, so tools that read `JAVA_HOME` use Java 8.

#### Scenario: JAVA_HOME is set in a new shell
- **WHEN** the user opens a new shell and prints `JAVA_HOME`
- **THEN** it is non-empty and points at a Java 8 JDK installation

#### Scenario: JAVA_HOME and java agree
- **WHEN** the user compares the JDK reported by `java -version` with the JDK under `JAVA_HOME`
- **THEN** both refer to the same Java 8 installation

### Requirement: The toolchain does not depend on a project devShell
The toolchain SHALL be provided by the user profile alone: the flake SHALL NOT expose a devShell for the OMS project, and the four tools SHALL resolve without any direnv environment loaded.

#### Scenario: No OMS devShell is exposed
- **WHEN** the flake's devShells are listed
- **THEN** no `fc-es-starter-pack` devShell appears

#### Scenario: Tools work without direnv
- **WHEN** the user runs `java -version`, `mvn -v`, `node --version` and `jq --version` in a directory with no `.envrc` and no direnv environment loaded
- **THEN** all four commands succeed

### Requirement: Dev-shell documentation matches the flake
The repository documentation SHALL list only devShells that the flake exposes; the dev-shell table SHALL NOT mention a shell for the OMS project.

#### Scenario: Documentation lists no OMS shell
- **WHEN** the dev-shell table in the repository instructions is read
- **THEN** it contains no `fc-es-starter-pack` row

#### Scenario: Every documented shell exists
- **WHEN** each shell named in the dev-shell table is looked up in the flake's devShells
- **THEN** every one of them exists
