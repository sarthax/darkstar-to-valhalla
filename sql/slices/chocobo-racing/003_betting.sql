-- Chocobo racing bets: additive, racing-only, InnoDB. One row per ticket sold; the row, not the item, is the authority.
-- v2: pending -> charge_try -> charged -> issue_try -> issued -> paywin_try/payref_try/dispose_try -> terminal.
-- charged -> void_try -> void. An intent state is uncertain; never automatically replay it.
-- Reads and alters no gameplay table. Re-running is harmless.
CREATE TABLE IF NOT EXISTS circuit_wager (
    serial BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    race_no BIGINT NOT NULL,
    pair TINYINT UNSIGNED NOT NULL,
    quills SMALLINT UNSIGNED NOT NULL,
    cost INT UNSIGNED NOT NULL,
    buyer INT UNSIGNED NOT NULL,
    state VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    payout BIGINT UNSIGNED NULL,
    redeemer INT UNSIGNED NULL,
    created BIGINT NOT NULL,
    updated BIGINT NOT NULL,
    PRIMARY KEY (serial),
    KEY wager_race (race_no, state),
    KEY wager_buyer (buyer, state),
    KEY wager_redeemer (redeemer, state)
) ENGINE=InnoDB;

INSERT INTO circuit_schema_version (component, schema_version)
VALUES ('chocobo-betting', 2)
ON DUPLICATE KEY UPDATE schema_version = schema_version;
-- Existing v1 rows may contain ambiguous paid/claimed effects. Do not silently upgrade or drop them.
