-- ========================================================================
-- =                       ICELAND   - FRONT                              =
-- ========================================================================
-- Must be loaded after BBG Expanded (LoadOrder 100). The Lawspeaker is replaced by the Huscarl.
DELETE FROM PlayerItems WHERE CivilizationType='CIVILIZATION_SUK_ICELAND' AND Type IN ('UNIT_SUK_LAWSPEAKER', 'UNIT_BBG_HUSCARL');
INSERT INTO PlayerItems (Domain, CivilizationType, LeaderType, Type, Name, Description, Icon, SortIndex)
    SELECT Domain, CivilizationType, LeaderType, 'UNIT_BBG_HUSCARL', 'LOC_UNIT_BBG_HUSCARL_NAME', 'LOC_UNIT_BBG_HUSCARL_DESCRIPTION', 'ICON_UNIT_BBG_HUSCARL', 10
    FROM Players WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
