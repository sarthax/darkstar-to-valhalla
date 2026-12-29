-- Chocobo racing storage: additive, racing-only, InnoDB. Creates three tables and a version marker.
-- It reads and alters no gameplay table. The layout is the qualified persistence contract
-- (tools/chocobo-racing-sim/recurring/persistence/mariadb.sql) with a circuit_ prefix. Re-running is harmless.
CREATE TABLE IF NOT EXISTS circuit_schema_version (
    component VARBINARY(32) NOT NULL PRIMARY KEY,
    schema_version SMALLINT UNSIGNED NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_configuration (
    key_check BINARY(32) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_race (
    `key` VARCHAR(220) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    version VARCHAR(160) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    number BIGINT NOT NULL,
    status VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    ends BIGINT NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    payload MEDIUMBLOB NOT NULL,
    mac BINARY(32) NOT NULL,
    quarantined TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`key`),
    UNIQUE KEY race_identity (version, number),
    KEY race_due (version, quarantined, status, ends, number)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_clock (
    version VARCHAR(160) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    observed BIGINT NOT NULL,
    acknowledged BIGINT NULL,
    PRIMARY KEY (version)
) ENGINE=InnoDB;

INSERT INTO circuit_schema_version (component, schema_version)
VALUES ('chocobo-racing', 1)
ON DUPLICATE KEY UPDATE schema_version = VALUES(schema_version);
