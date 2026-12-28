# Chocobo racing schema proposal

`001_create_runtime_schema.sql` is a proposed additive InnoDB migration only.
It has not been applied or connected to a database. Do not import it until the
shared runtime reservation is released and a separate owner approves migration.

The script creates a component-version marker, immutable field snapshots,
mutable fenced race state, immutable result rows and scheduler clock/lease
state. It does not alter player, inventory, betting, currency or existing
gameplay tables. It performs no destructive operation.

## Disable and rollback

1. Disable `chocobo_racing_enabled` and restart map servers using a separately
   approved maintenance plan.
2. Verify all racing workers are stopped and preserve all rows/evidence.
3. Continue read-only access to already completed results until a reviewed
   retention plan is approved.
4. Do not drop tables as rollback. A later cleanup is a separately authorized,
   reviewed operation after retention and backups are established.

## NPC rows

`004_circuit_npcs.sql` replaces the zone 70 NPC rows used by the circuit grounds. See
`docs/slices/chocobo-racing/CIRCUIT-GROUNDS.md`.
