-- ========================================================================
-- =                              ARMENIA                                 =
-- ========================================================================
-- Every insert is conditioned by the presence of the civilization or of the leader: they are two separate mods.

-- ==================
-- === TIGRANES II ==
-- ==================
-- The original trait is replaced by a new one: the original lua gives actions back on promotion to the owner of the original trait.
INSERT INTO Types (Type, Kind)
    SELECT 'TRAIT_LEADER_BBG_TIGRANES_II_UA', 'KIND_TRAIT'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO Traits (TraitType, Name, Description)
    SELECT 'TRAIT_LEADER_BBG_TIGRANES_II_UA', 'LOC_TRAIT_LEADER_CVS_TIGRANES_II_UA_NAME', 'LOC_TRAIT_LEADER_CVS_TIGRANES_II_UA_DESCRIPTION'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
DELETE FROM LeaderTraits WHERE TraitType='TRAIT_LEADER_CVS_TIGRANES_II_UA';
DELETE FROM TraitModifiers WHERE TraitType='TRAIT_LEADER_CVS_TIGRANES_II_UA';
INSERT INTO LeaderTraits (LeaderType, TraitType)
    SELECT 'LEADER_CVS_TIGRANES_II', 'TRAIT_LEADER_BBG_TIGRANES_II_UA'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');

-- +2 Combat Strength when fighting on Hills
INSERT INTO Types (Type, Kind)
    SELECT 'BBG_ABILITY_TIGRANES_HILLS_COMBAT', 'KIND_ABILITY'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO TypeTags (Type, Tag)
    SELECT 'BBG_ABILITY_TIGRANES_HILLS_COMBAT', 'CLASS_ALL_COMBAT_UNITS'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive)
    SELECT 'BBG_ABILITY_TIGRANES_HILLS_COMBAT', 'LOC_BBG_ABILITY_TIGRANES_HILLS_COMBAT_NAME', 'LOC_BBG_ABILITY_TIGRANES_HILLS_COMBAT_DESC', 1
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
-- Subject requirement, same as Menelik: the plot taken into account is the one of the attacked unit
-- 26/12/26 Subject instead of Owner, which used the plot of the Armenian unit even when attacking
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_TIGRANES_HILLS_COMBAT', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'PLOT_IS_HILLS_REQUIREMENTS'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_TIGRANES_HILLS_COMBAT', 'Amount', 2
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO ModifierStrings (ModifierId, Context, Text)
    SELECT 'BBG_TIGRANES_HILLS_COMBAT', 'Preview', 'LOC_MODIFIER_CVS_TIGRANES_II_UA_HILL_STRENGTH_DESCRIPTION'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
    SELECT 'BBG_ABILITY_TIGRANES_HILLS_COMBAT', 'BBG_TIGRANES_HILLS_COMBAT'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_TIGRANES_HILLS_COMBAT_GIVER', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_TIGRANES_HILLS_COMBAT_GIVER', 'AbilityType', 'BBG_ABILITY_TIGRANES_HILLS_COMBAT'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_LEADER_BBG_TIGRANES_II_UA', 'BBG_TIGRANES_HILLS_COMBAT_GIVER'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TIGRANES_II');

-- Upgraded units get their actions back: see lua/BBG_Expanded/Armenia.lua

-- ==================
-- === STONE CURTAIN
-- ==================
-- Start bias: Hills T5 and Stone T5 only
DELETE FROM StartBiasTerrains WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA';
DELETE FROM StartBiasResources WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA';
DELETE FROM StartBiasFeatures WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA';
DELETE FROM StartBiasRivers WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA';
INSERT INTO StartBiasTerrains (CivilizationType, TerrainType, Tier)
    SELECT 'CIVILIZATION_CVS_ARMENIA', TerrainType, 5 FROM Terrains
    WHERE TerrainType IN ('TERRAIN_GRASS_HILLS', 'TERRAIN_PLAINS_HILLS')
    AND EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO StartBiasResources (CivilizationType, ResourceType, Tier)
    SELECT 'CIVILIZATION_CVS_ARMENIA', 'RESOURCE_STONE', 5
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');

-- Remove the original bonuses (alliance points, city strength and ranged strike per Mountain)
DELETE FROM TraitModifiers WHERE TraitType='TRAIT_CIVILIZATION_CVS_ARMENIA_UA';

-- Alliance points +25%: the unit is a quarter of point, an alliance gives 4 of them per turn (ALLIANCE_POINTS_MULTIPLIER)
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_ARMENIA_ALLIANCE_POINTS', 'MODIFIER_PLAYER_ADJUST_ALLIANCE_POINTS'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_ARMENIA_ALLIANCE_POINTS', 'Amount', 1
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');

-- +1 Production on Quarries in cities with a Temple
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', 'BBG_UTILS_CITY_HAS_BUILDING_TEMPLE'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION_MODIFIER', 'MODIFIER_CITY_PLOT_YIELDS_ADJUST_PLOT_YIELD', 'PLOT_HAS_QUARRY_REQUIREMENTS'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION', 'ModifierId', 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION_MODIFIER'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION_MODIFIER', 'YieldType', 'YIELD_PRODUCTION'
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION_MODIFIER', 'Amount', 1
    WHERE EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');

INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_CIVILIZATION_CVS_ARMENIA_UA', ModifierId FROM Modifiers
    WHERE ModifierId IN ('BBG_ARMENIA_ALLIANCE_POINTS', 'BBG_ARMENIA_TEMPLE_QUARRY_PRODUCTION');

-- +1 Amenity on every matching district from the first Great Person of each type.
-- Not linked to the trait: attached to the player by lua/BBG_Expanded/Armenia.lua, which uses this list as the eligible types.
-- Theater Square: Great Writer only.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_ARMENIA_AMENITY_' || GreatPersonClassType, 'MODIFIER_PLAYER_DISTRICTS_ADJUST_DISTRICT_AMENITY', REPLACE(DistrictType, 'DISTRICT_', 'DISTRICT_IS_')
    FROM GreatPersonClasses
    WHERE GreatPersonClassType IN ('GREAT_PERSON_CLASS_GENERAL', 'GREAT_PERSON_CLASS_ADMIRAL', 'GREAT_PERSON_CLASS_ENGINEER', 'GREAT_PERSON_CLASS_MERCHANT',
        'GREAT_PERSON_CLASS_PROPHET', 'GREAT_PERSON_CLASS_SCIENTIST', 'GREAT_PERSON_CLASS_WRITER')
    AND EXISTS (SELECT 1 FROM Civilizations WHERE CivilizationType='CIVILIZATION_CVS_ARMENIA');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 1 FROM Modifiers WHERE substr(ModifierId, 1, 20)='BBG_ARMENIA_AMENITY_';

-- ==================
-- ==== AYRUDZI =====
-- ==================
-- Heavy cavalry replacing the Knight: 52 combat, 220 production, 10 iron
-- Faith purchase (trait) is kept from the original unit.
-- 26/12/26 52 combat (from 53), +5 against cavalry units, no more move after attacking
UPDATE Units SET Combat=52, Cost=220, BaseMoves=4, Maintenance=4, PrereqTech='TECH_STIRRUPS', PrereqCivic=NULL, StrategicResource='RESOURCE_IRON',
    PromotionClass='PROMOTION_CLASS_HEAVY_CAVALRY', ObsoleteTech=NULL, MandatoryObsoleteTech='TECH_COMBUSTION'
    WHERE UnitType='UNIT_CVS_ARMENIA_UU';
INSERT OR REPLACE INTO Units_XP2 (UnitType, ResourceCost)
    SELECT UnitType, 10 FROM Units WHERE UnitType='UNIT_CVS_ARMENIA_UU';
UPDATE UnitReplaces SET ReplacesUnitType='UNIT_KNIGHT' WHERE CivUniqueUnitType='UNIT_CVS_ARMENIA_UU';
UPDATE UnitUpgrades SET UpgradeUnit='UNIT_CUIRASSIER' WHERE Unit='UNIT_CVS_ARMENIA_UU';
UPDATE TypeTags SET Tag='CLASS_HEAVY_CAVALRY' WHERE Type='UNIT_CVS_ARMENIA_UU' AND Tag='CLASS_LIGHT_CAVALRY';
DELETE FROM UnitAiInfos WHERE UnitType='UNIT_CVS_ARMENIA_UU' AND AiType='UNITAI_EXPLORE';
DELETE FROM UnitAbilityModifiers WHERE UnitAbilityType='ABILITY_CVS_ARMENIA_UU' AND ModifierId='MODIFIER_CVS_ARMENIA_UU_ATTACK_MOVE';
-- Same requirement set as the anti-cavalry bonus: light, heavy and ranged cavalry
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_AYRUDZI_COMBAT_VS_CAVALRY', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'ANTI_CAVALRY_OPPONENT_REQUIREMENTS'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_ARMENIA_UU');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_AYRUDZI_COMBAT_VS_CAVALRY', 'Amount', 5
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_ARMENIA_UU');
INSERT INTO ModifierStrings (ModifierId, Context, Text)
    SELECT 'BBG_AYRUDZI_COMBAT_VS_CAVALRY', 'Preview', 'LOC_BBG_AYRUDZI_COMBAT_VS_CAVALRY_DESC'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_ARMENIA_UU');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
    SELECT 'ABILITY_CVS_ARMENIA_UU', 'BBG_AYRUDZI_COMBAT_VS_CAVALRY'
    WHERE EXISTS (SELECT 1 FROM UnitAbilities WHERE UnitAbilityType='ABILITY_CVS_ARMENIA_UU');

-- ==================
-- ====== VANK ======
-- ==================
-- Same cost and citizen yield as the other unique districts, no more Hills only rule and Great Engineer point
UPDATE Districts SET Cost=30, CostProgressionParam1=35 WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI';
UPDATE District_CitizenYieldChanges SET YieldChange=3 WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI' AND YieldType='YIELD_FAITH';
DELETE FROM District_ValidTerrains WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI';
DELETE FROM District_GreatPersonPoints WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI' AND GreatPersonClassType='GREAT_PERSON_CLASS_ENGINEER';

-- Quarries on any land terrain in cities with a Vank.
-- The original fake improvement, turned into a Quarry by the original lua, can no longer be placed.
DELETE FROM DistrictModifiers WHERE ModifierId='MODIFIER_CVS_ARMENIA_UI_VALID_IMPROVEMENT';

INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_REQUIRES_CITY_HAS_VANK', 'REQUIREMENT_CITY_HAS_DISTRICT'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_REQUIRES_CITY_HAS_VANK', 'DistrictType', 'DISTRICT_CVS_ARMENIA_UI'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_CITY_HAS_VANK_REQSET', 'REQUIREMENTSET_TEST_ALL'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_CITY_HAS_VANK_REQSET', 'BBG_REQUIRES_CITY_HAS_VANK'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_VANK_QUARRY_' || TerrainType, 'MODIFIER_PLAYER_CITIES_ADJUST_IMPROVEMENT_VALID_TERRAIN', 'BBG_CITY_HAS_VANK_REQSET'
    FROM Terrains WHERE Mountain=0 AND Water=0
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'ImprovementType', 'IMPROVEMENT_QUARRY' FROM Modifiers WHERE substr(ModifierId, 1, 16)='BBG_VANK_QUARRY_';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'TerrainType', substr(ModifierId, 17) FROM Modifiers WHERE substr(ModifierId, 1, 16)='BBG_VANK_QUARRY_';

-- Districts adjacent to a Vank give +1 Great Person point of their type, whatever the number of Vanks. Theater Square: Great Writer only.
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_REQUIRES_PLOT_ADJACENT_TO_VANK', 'REQUIREMENT_PLOT_ADJACENT_DISTRICT_TYPE_MATCHES'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_REQUIRES_PLOT_ADJACENT_TO_VANK', 'DistrictType', 'DISTRICT_CVS_ARMENIA_UI'
    WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_VANK_ADJACENT_' || DistrictType || '_REQSET', 'REQUIREMENTSET_TEST_ALL' FROM Districts
    WHERE DistrictType IN ('DISTRICT_ENCAMPMENT', 'DISTRICT_HARBOR', 'DISTRICT_INDUSTRIAL_ZONE', 'DISTRICT_COMMERCIAL_HUB', 'DISTRICT_HOLY_SITE', 'DISTRICT_CAMPUS', 'DISTRICT_THEATER')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT RequirementSetId, 'BBG_REQUIRES_PLOT_ADJACENT_TO_VANK' FROM RequirementSets
    WHERE substr(RequirementSetId, 1, 18)='BBG_VANK_ADJACENT_';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT RequirementSetId, REPLACE(REPLACE(RequirementSetId, 'BBG_VANK_ADJACENT_DISTRICT_', 'REQUIRES_DISTRICT_IS_'), '_REQSET', '') FROM RequirementSets
    WHERE substr(RequirementSetId, 1, 18)='BBG_VANK_ADJACENT_';

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_VANK_ADJACENT_' || GreatPersonClassType, 'MODIFIER_PLAYER_DISTRICTS_ADJUST_GREAT_PERSON_POINTS', 'BBG_VANK_ADJACENT_' || DistrictType || '_REQSET'
    FROM GreatPersonClasses
    WHERE GreatPersonClassType IN ('GREAT_PERSON_CLASS_GENERAL', 'GREAT_PERSON_CLASS_ADMIRAL', 'GREAT_PERSON_CLASS_ENGINEER', 'GREAT_PERSON_CLASS_MERCHANT',
        'GREAT_PERSON_CLASS_PROPHET', 'GREAT_PERSON_CLASS_SCIENTIST', 'GREAT_PERSON_CLASS_WRITER')
    AND EXISTS (SELECT 1 FROM Districts WHERE DistrictType='DISTRICT_CVS_ARMENIA_UI');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'GreatPersonClassType', substr(ModifierId, 19) FROM Modifiers WHERE substr(ModifierId, 1, 18)='BBG_VANK_ADJACENT_';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 1 FROM Modifiers WHERE substr(ModifierId, 1, 18)='BBG_VANK_ADJACENT_';

INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_CIVILIZATION_DISTRICT_CVS_ARMENIA_UI', ModifierId FROM Modifiers
    WHERE substr(ModifierId, 1, 16)='BBG_VANK_QUARRY_' OR substr(ModifierId, 1, 18)='BBG_VANK_ADJACENT_';

-- Stone Circles: the original civilization restricts the belief to Quarries on resources for every player
UPDATE Modifiers SET SubjectRequirementSetId='PLOT_HAS_QUARRY_REQUIREMENTS'
    WHERE ModifierId='STONE_CIRCLES_QUARRY_FAITH_MODIFIER' AND SubjectRequirementSetId='REQSET_CVS_ARMENIA_UI_HAS_QUARRIED_RESOURCE';
UPDATE Beliefs SET Description='LOC_BELIEF_STONE_CIRCLES_DESCRIPTION'
    WHERE BeliefType='BELIEF_STONE_CIRCLES' AND Description='LOC_CVS_ARMENIA_UI_STONE_CIRCLES_DESCRIPTION';
