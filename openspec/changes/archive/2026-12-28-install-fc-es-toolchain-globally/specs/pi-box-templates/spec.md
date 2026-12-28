# Spec Delta

## MODIFIED Requirements

### Requirement: java8 template

The `java8` template SHALL provide the grants a Java 8 project needs on this host, relying on the host's globally installed Java 8 JDK and Maven 3.6.3 from the user's profile instead of a project devShell. Its profile SHALL grant the host Maven local repository (`~/.m2`) so downloaded dependencies persist across sandbox runs.

#### Scenario: Toolchain reports the pinned versions
- **WHEN** `mvn -version` runs inside a sandbox scaffolded from `java8`
- **THEN** it reports Maven 3.6.3 running on a Java 8 JDK from the host toolchain

#### Scenario: Maven cache survives runs
- **WHEN** a second sandbox run executes `mvn test` after a first run downloaded the dependencies
- **THEN** dependencies already in the host Maven local repository are reused and are not re-downloaded
