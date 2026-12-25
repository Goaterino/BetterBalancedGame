-- ========================================================================
-- =                             MALAYSIA                                 =
-- ========================================================================
-- Every INSERT is guarded: this file is also loaded when the civilization is absent.

-- ------------------------------------------------------------------------
-- Remove the original bonuses
-- ------------------------------------------------------------------------
DELETE FROM TraitModifiers WHERE ModifierId IN (
    'MODIFIER_CVS_MALAYSIA_UA_TRADE_CAPACITY_ATTACH',
    'MODIFIER_CVS_MALAYSIA_UI_CULTURE_ATTACH',
    'MODIFIER_CVS_MALAYSIA_UI_TRADING_POST');
DELETE FROM ImprovementModifiers WHERE ModifierId IN (
    'MODIFIER_CVS_MALAYSIA_UA_TRADE_CULTURE',
    'MODIFIER_CVS_MALAYSIA_UA_TRADE_GOLD');
DELETE FROM UnitAbilityModifiers WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU';

-- The original quest script looks for players owning TRAIT_CIVILIZATION_CVS_MALAYSIA_UA.
-- Moving the civilization to a BBG trait makes it inert (quests are handled in lua/BBG_Expanded/Malaysia.lua).
INSERT INTO Types (Type, Kind)
    SELECT 'BBG_TRAIT_CIVILIZATION_MALAYSIA_UA', 'KIND_TRAIT'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO Traits (TraitType, Name, Description)
    SELECT 'BBG_TRAIT_CIVILIZATION_MALAYSIA_UA', 'LOC_TRAIT_CIVILIZATION_CVS_MALAYSIA_UA_NAME', 'LOC_TRAIT_CIVILIZATION_CVS_MALAYSIA_UA_DESCRIPTION'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO CivilizationTraits (CivilizationType, TraitType)
    SELECT 'CIVILIZATION_CVS_MALAYSIA', 'BBG_TRAIT_CIVILIZATION_MALAYSIA_UA'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO ExcludedAdjacencies (TraitType, YieldChangeId)
    SELECT 'BBG_TRAIT_CIVILIZATION_MALAYSIA_UA', YieldChangeId FROM ExcludedAdjacencies
    WHERE TraitType='TRAIT_CIVILIZATION_CVS_MALAYSIA_UA'
    AND EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
DELETE FROM CivilizationTraits WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA' AND TraitType='TRAIT_CIVILIZATION_CVS_MALAYSIA_UA';

-- ------------------------------------------------------------------------
-- Start bias: T1 coast only
-- ------------------------------------------------------------------------
DELETE FROM StartBiasTerrains WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA';
DELETE FROM StartBiasFeatures WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA';
DELETE FROM StartBiasResources WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA';
DELETE FROM StartBiasRivers WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA';
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
    SELECT 'CIVILIZATION_CVS_MALAYSIA', 'TERRAIN_COAST', 1
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');

-- ------------------------------------------------------------------------
-- Alam Melayu: +1 trade route capacity per city-state Malaysia is suzerain of
-- ------------------------------------------------------------------------
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_MALAYSIA_PLAYER_IS_MALAYSIA_REQUIREMENT', 'REQUIREMENT_PLAYER_TYPE_MATCHES'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_MALAYSIA_PLAYER_IS_MALAYSIA_REQUIREMENT', 'CivilizationType', 'CIVILIZATION_CVS_MALAYSIA'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_MALAYSIA_IS_SUZERAIN_REQSET', 'REQUIREMENTSET_TEST_ALL'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_MALAYSIA_IS_SUZERAIN_REQSET', RequirementId FROM Requirements
    WHERE RequirementId IN ('BBG_MALAYSIA_PLAYER_IS_MALAYSIA_REQUIREMENT', 'REQUIRES_PLAYER_IS_SUZERAIN')
    AND EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_MALAYSIA_SUZERAIN_TRADE_CAPACITY_GIVER', 'MODIFIER_ALL_PLAYERS_ATTACH_MODIFIER', 'BBG_MALAYSIA_IS_SUZERAIN_REQSET'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_MALAYSIA_SUZERAIN_TRADE_CAPACITY', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_SUZERAIN_TRADE_CAPACITY_GIVER', 'ModifierId', 'BBG_MALAYSIA_SUZERAIN_TRADE_CAPACITY'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_SUZERAIN_TRADE_CAPACITY', 'Amount', 1
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');
-- Trait shared by all city-states
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'MINOR_CIV_DEFAULT_TRAIT', 'BBG_MALAYSIA_SUZERAIN_TRADE_CAPACITY_GIVER'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_MALAYSIA');

-- ------------------------------------------------------------------------
-- Lancaran: replaces the Cog, same statistics
-- ------------------------------------------------------------------------
-- Combat is set in Units.sql, with the Cog.
-- Without the Cog the unit keeps its original slot (Caravel) and statistics.
UPDATE Units SET
    BaseSightRange=(SELECT BaseSightRange FROM Units WHERE UnitType='UNIT_DLV_COG'),
    BaseMoves=(SELECT BaseMoves FROM Units WHERE UnitType='UNIT_DLV_COG'),
    Cost=(SELECT Cost FROM Units WHERE UnitType='UNIT_DLV_COG'),
    Maintenance=(SELECT Maintenance FROM Units WHERE UnitType='UNIT_DLV_COG'),
    PrereqTech=(SELECT PrereqTech FROM Units WHERE UnitType='UNIT_DLV_COG'),
    PrereqCivic=(SELECT PrereqCivic FROM Units WHERE UnitType='UNIT_DLV_COG'),
    PseudoYieldType=(SELECT PseudoYieldType FROM Units WHERE UnitType='UNIT_DLV_COG'),
    StrategicResource=(SELECT StrategicResource FROM Units WHERE UnitType='UNIT_DLV_COG'),
    ObsoleteTech=(SELECT ObsoleteTech FROM Units WHERE UnitType='UNIT_DLV_COG'),
    ObsoleteCivic=(SELECT ObsoleteCivic FROM Units WHERE UnitType='UNIT_DLV_COG'),
    MandatoryObsoleteTech=(SELECT MandatoryObsoleteTech FROM Units WHERE UnitType='UNIT_DLV_COG'),
    MandatoryObsoleteCivic=(SELECT MandatoryObsoleteCivic FROM Units WHERE UnitType='UNIT_DLV_COG')
    WHERE UnitType='UNIT_CVS_MALAYSIA_UU' AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_DLV_COG');
UPDATE UnitReplaces SET ReplacesUnitType='UNIT_DLV_COG'
    WHERE CivUniqueUnitType='UNIT_CVS_MALAYSIA_UU' AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_DLV_COG');
UPDATE UnitUpgrades SET UpgradeUnit=(SELECT UpgradeUnit FROM UnitUpgrades WHERE Unit='UNIT_DLV_COG')
    WHERE Unit='UNIT_CVS_MALAYSIA_UU' AND EXISTS (SELECT 1 FROM UnitUpgrades WHERE Unit='UNIT_DLV_COG');

-- Starts with a free promotion, ocean tiles cost 1 movement
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_MALAYSIA_LANCARAN_FREE_PROMOTION', 'MODIFIER_PLAYER_UNIT_ADJUST_GRANT_EXPERIENCE'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_MALAYSIA_LANCARAN_OCEAN_MOVEMENT', 'MODIFIER_PLAYER_UNIT_ADJUST_IGNORE_TERRAIN_COST'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_LANCARAN_FREE_PROMOTION', 'Amount', -1
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_LANCARAN_OCEAN_MOVEMENT', 'Type', 'TERRAIN_OCEAN'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_LANCARAN_OCEAN_MOVEMENT', 'Ignore', 1
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
    SELECT 'ABILITY_CVS_MALAYSIA_UU', ModifierId FROM Modifiers
    WHERE ModifierId IN ('BBG_MALAYSIA_LANCARAN_FREE_PROMOTION', 'BBG_MALAYSIA_LANCARAN_OCEAN_MOVEMENT')
    AND EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');

-- +3 Combat Strength for the turn if it starts it on an ocean tile: ability given and removed in lua/BBG_Expanded/Malaysia.lua
INSERT INTO Types (Type, Kind)
    SELECT 'BBG_ABILITY_LANCARAN_OCEAN_START', 'KIND_ABILITY'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO TypeTags (Type, Tag)
    SELECT 'BBG_ABILITY_LANCARAN_OCEAN_START', 'CLASS_CVS_MALAYSIA_UU'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive)
    SELECT 'BBG_ABILITY_LANCARAN_OCEAN_START', 'LOC_BBG_ABILITY_LANCARAN_OCEAN_START_NAME', 'LOC_BBG_ABILITY_LANCARAN_OCEAN_START_DESC', 1
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_LANCARAN_OCEAN_START_COMBAT', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_LANCARAN_OCEAN_START_COMBAT', 'Amount', 3
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO ModifierStrings (ModifierId, Context, Text)
    SELECT 'BBG_LANCARAN_OCEAN_START_COMBAT', 'Preview', 'LOC_BBG_LANCARAN_OCEAN_START_COMBAT_DESC'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
    SELECT 'BBG_ABILITY_LANCARAN_OCEAN_START', 'BBG_LANCARAN_OCEAN_START_COMBAT'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_MALAYSIA_UU');

-- ------------------------------------------------------------------------
-- Dermaga
-- ------------------------------------------------------------------------
UPDATE Districts SET Cost=30, CostProgressionParam1=35 WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI';
UPDATE District_CitizenYieldChanges SET YieldChange=(SELECT YieldChange FROM District_CitizenYieldChanges WHERE DistrictType='DISTRICT_HARBOR' AND YieldType='YIELD_GOLD')
    WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI' AND YieldType='YIELD_GOLD';
-- BBG housing of the Harbor, as for the Cothon and the Royal Navy Dockyard
INSERT INTO DistrictModifiers (DistrictType, ModifierId)
    SELECT 'DISTRICT_CVS_MALAYSIA_UI', 'BBG_HARBOR_HOUSING'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');

INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQUIREMENT', 'REQUIREMENT_CITY_HAS_DISTRICT'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_MALAYSIA_CITY_HAS_SHIPYARD_REQUIREMENT', 'REQUIREMENT_CITY_HAS_BUILDING'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_MALAYSIA_PLOT_IS_IMPROVED_REQUIREMENT', 'REQUIREMENT_PLOT_HAS_ANY_IMPROVEMENT'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQUIREMENT', 'DistrictType', 'DISTRICT_CVS_MALAYSIA_UI'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_MALAYSIA_CITY_HAS_SHIPYARD_REQUIREMENT', 'BuildingType', 'BUILDING_SHIPYARD'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQSET', 'REQUIREMENTSET_TEST_ALL'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_MALAYSIA_CITY_HAS_DERMAGA_AND_SHIPYARD_REQSET', 'REQUIREMENTSET_TEST_ALL'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_MALAYSIA_PLOT_IS_IMPROVED_COAST_REQSET', 'REQUIREMENTSET_TEST_ALL'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQSET', 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQUIREMENT'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_MALAYSIA_CITY_HAS_DERMAGA_AND_SHIPYARD_REQSET', RequirementId FROM Requirements
    WHERE RequirementId IN ('BBG_MALAYSIA_CITY_HAS_DERMAGA_REQUIREMENT', 'BBG_MALAYSIA_CITY_HAS_SHIPYARD_REQUIREMENT')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_MALAYSIA_PLOT_IS_IMPROVED_COAST_REQSET', RequirementId FROM Requirements
    WHERE RequirementId IN ('REQUIRES_PLOT_HAS_COAST', 'BBG_MALAYSIA_PLOT_IS_IMPROVED_REQUIREMENT')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');

-- +1 culture on improved coast, and on unimproved coast with a shipyard: never both on the same tile
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE_GIVER', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQSET'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE', 'MODIFIER_CITY_PLOT_YIELDS_ADJUST_PLOT_YIELD', 'BBG_MALAYSIA_PLOT_IS_IMPROVED_COAST_REQSET'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE_GIVER', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', 'BBG_MALAYSIA_CITY_HAS_DERMAGA_AND_SHIPYARD_REQSET'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE', 'MODIFIER_CITY_PLOT_YIELDS_ADJUST_PLOT_YIELD', 'PLOT_HAS_UNIMPROVED_COAST_REQUIREMENTS'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
-- Trading post in the city
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_MALAYSIA_DERMAGA_TRADING_POST', 'MODIFIER_PLAYER_CITIES_GRANT_TRADING_POST', 'BBG_MALAYSIA_CITY_HAS_DERMAGA_REQSET'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');

INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE_GIVER', 'ModifierId', 'BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE_GIVER', 'ModifierId', 'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'YieldType', 'YIELD_CULTURE' FROM Modifiers
    WHERE ModifierId IN ('BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE', 'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 1 FROM Modifiers
    WHERE ModifierId IN ('BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE', 'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');

INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_CIVILIZATION_MALAYSIA_UI', ModifierId FROM Modifiers
    WHERE ModifierId IN (
        'BBG_MALAYSIA_DERMAGA_IMPROVED_COAST_CULTURE_GIVER',
        'BBG_MALAYSIA_DERMAGA_UNIMPROVED_COAST_CULTURE_GIVER',
        'BBG_MALAYSIA_DERMAGA_TRADING_POST')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_MALAYSIA_UI');
