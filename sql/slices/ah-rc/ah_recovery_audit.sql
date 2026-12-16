-- AH-RECOVERY-1: audit of operator corrections made by tools/ah_recovery.py. New table; no existing table is altered.
CREATE TABLE IF NOT EXISTS `ah_recovery_audit` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT,
  `at`          int(10) unsigned NOT NULL,
  `operator`    varchar(32) NOT NULL,
  `reason`      varchar(255) NOT NULL,
  `kind`        varchar(8) NOT NULL,
  `listing_id`  int(10) unsigned NOT NULL,
  `action`      varchar(12) NOT NULL,
  `refund`      int(10) unsigned NOT NULL DEFAULT 0,
  `before_row`  text NOT NULL,
  PRIMARY KEY (`id`),
  KEY `listing` (`listing_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
