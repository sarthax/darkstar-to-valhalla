-- PROPOSED ONLY. Do not import without separate runtime authorization.
-- All mutations must use InnoDB and a dedicated racing connection.
CREATE TABLE IF NOT EXISTS circuit_schema_version (
    component VARBINARY(32) NOT NULL PRIMARY KEY,
    schema_version SMALLINT UNSIGNED NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_schedule_version (
    circuit VARBINARY(32) NOT NULL,
    schedule_version VARBINARY(160) NOT NULL,
    config_version SMALLINT UNSIGNED NOT NULL,
    config_payload BLOB NOT NULL,
    PRIMARY KEY (circuit, schedule_version)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_race_field (
    circuit VARBINARY(32) NOT NULL,
    schedule_version VARBINARY(160) NOT NULL,
    race_no BIGINT NOT NULL,
    display_no INT UNSIGNED NOT NULL,
    grade TINYINT UNSIGNED NOT NULL,
    color TINYINT UNSIGNED NOT NULL,
    weather TINYINT UNSIGNED NOT NULL,
    field_seed INT UNSIGNED NOT NULL,
    simulator_seed INT UNSIGNED NOT NULL,
    field_version SMALLINT UNSIGNED NOT NULL,
    simulator_version VARBINARY(80) NOT NULL,
    published_at BIGINT NOT NULL,
    betting_opens_at BIGINT NOT NULL,
    betting_closes_at BIGINT NOT NULL,
    starts_at BIGINT NOT NULL,
    ends_at BIGINT NOT NULL,
    field_payload MEDIUMBLOB NOT NULL,
    field_mac BINARY(32) NOT NULL,
    PRIMARY KEY (circuit, schedule_version, race_no),
    CONSTRAINT circuit_field_schedule_fk FOREIGN KEY (circuit, schedule_version)
        REFERENCES circuit_schedule_version (circuit, schedule_version)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_race_state (
    circuit VARBINARY(32) NOT NULL,
    schedule_version VARBINARY(160) NOT NULL,
    race_no BIGINT NOT NULL,
    state VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    owner_token BINARY(16) DEFAULT NULL,
    lease_until BIGINT DEFAULT NULL,
    started_at BIGINT DEFAULT NULL,
    committed_at BIGINT DEFAULT NULL,
    completed_at BIGINT DEFAULT NULL,
    reason VARCHAR(80) DEFAULT NULL,
    state_payload MEDIUMBLOB DEFAULT NULL,
    PRIMARY KEY (circuit, schedule_version, race_no),
    KEY circuit_race_recovery_idx (circuit, schedule_version, state, race_no),
    CONSTRAINT circuit_state_field_fk FOREIGN KEY (circuit, schedule_version, race_no)
        REFERENCES circuit_race_field (circuit, schedule_version, race_no)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_race_result (
    circuit VARBINARY(32) NOT NULL,
    schedule_version VARBINARY(160) NOT NULL,
    race_no BIGINT NOT NULL,
    committing_token BINARY(16) NOT NULL,
    result_version SMALLINT UNSIGNED NOT NULL,
    committed_at BIGINT NOT NULL,
    result_payload MEDIUMBLOB NOT NULL,
    result_mac BINARY(32) NOT NULL,
    PRIMARY KEY (circuit, schedule_version, race_no),
    CONSTRAINT circuit_result_field_fk FOREIGN KEY (circuit, schedule_version, race_no)
        REFERENCES circuit_race_field (circuit, schedule_version, race_no)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS circuit_scheduler_clock (
    circuit VARBINARY(32) NOT NULL,
    schedule_version VARBINARY(160) NOT NULL,
    observed_at BIGINT NOT NULL,
    acknowledged_at BIGINT DEFAULT NULL,
    scheduler_token BINARY(16) DEFAULT NULL,
    scheduler_lease_until BIGINT DEFAULT NULL,
    PRIMARY KEY (circuit, schedule_version),
    CONSTRAINT circuit_clock_schedule_fk FOREIGN KEY (circuit, schedule_version)
        REFERENCES circuit_schedule_version (circuit, schedule_version)
) ENGINE=InnoDB;

INSERT INTO circuit_schema_version(component, schema_version)
VALUES ('chocobo-racing', 1)
ON DUPLICATE KEY UPDATE schema_version = VALUES(schema_version);
