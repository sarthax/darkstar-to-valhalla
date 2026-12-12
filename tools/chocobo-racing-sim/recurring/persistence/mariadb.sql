-- Disposable qualification schema only. Do not import into DSP.
CREATE TABLE configuration (
    key_check BINARY(32) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE race (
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

CREATE TABLE clock (
    version VARCHAR(160) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    observed BIGINT NOT NULL,
    acknowledged BIGINT NULL,
    PRIMARY KEY (version)
) ENGINE=InnoDB;
