# redis Specification

## Purpose

Provides a local Redis server on the dev VM for project cache, session, and queue backends, reachable only over loopback.

## Requirements

### Requirement: Redis listens on loopback only
The system SHALL run a Redis server reachable over TCP on 127.0.0.1:6379 and a unix socket at `/run/redis/redis.sock`, and SHALL NOT accept connections on non-loopback interfaces.

#### Scenario: TCP connection from loopback succeeds
- **WHEN** a client on the VM connects to `127.0.0.1:6379` and issues `PING`
- **THEN** the server replies `PONG`

#### Scenario: No listener on non-loopback interfaces
- **WHEN** the system's active firewall/port state is inspected
- **THEN** no Redis port is open to non-loopback interfaces

### Requirement: Redis data survives service restarts
The system SHALL persist Redis data set to disk (RDB snapshots in `/var/lib/redis`) so keys remain available after a service restart.

#### Scenario: Key persists across restart
- **WHEN** a client sets a key and the `redis` service restarts
- **THEN** the key remains readable after startup

### Requirement: Redis CLI is available on PATH
The system SHALL provide the `redis-cli` binary on the system PATH.

#### Scenario: CLI connects to the local server
- **WHEN** a user runs `redis-cli ping`
- **THEN** the command connects to the local server without extra flags and prints `PONG`
