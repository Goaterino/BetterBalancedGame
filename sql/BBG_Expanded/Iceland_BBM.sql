-- ========================================================================
-- =                          ICELAND - BBM                               =
-- ========================================================================
-- 23/12/26 StartBias no jungle and no floodplains. StartBiasNegatives only exists in bbm, must be loaded after it
INSERT INTO StartBiasNegatives (CivilizationType, FeatureType, Tier)
    SELECT c.CivilizationType, f.FeatureType, 4 FROM Civilizations c JOIN Features f
    WHERE c.CivilizationType='CIVILIZATION_SUK_ICELAND'
    AND f.FeatureType IN ('FEATURE_JUNGLE', 'FEATURE_FLOODPLAINS', 'FEATURE_FLOODPLAINS_GRASSLAND', 'FEATURE_FLOODPLAINS_PLAINS');
