UPDATE ConfigEnabledUniqueUnits SET Enabled = 0;

UPDATE ConfigEnabledUniqueUnits SET Enabled = 1 WHERE Type IN ('UNIT_GERMAN_PANZER', 'UNIT_ROMAN_ONAGER', 'UNIT_ENGLISH_LONGBOWMAN');
-- 10/12/26 Tiger I is now the unique unit of Germany (both leaders), no longer Barbarossa only
-- UPDATE ConfigEnabledUniqueUnits SET OwnerType='LEADER_BARBAROSSA' WHERE Type='UNIT_GERMAN_PANZER';
UPDATE ConfigEnabledUniqueUnits SET OwnerType='CIVILIZATION_GERMANY' WHERE Type='UNIT_GERMAN_PANZER';
UPDATE ConfigEnabledUniqueUnits SET OwnerType='LEADER_JULIUS_CAESAR' WHERE Type='UNIT_ROMAN_ONAGER';
