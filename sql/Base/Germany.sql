-- Extra district comes at Guilds
INSERT OR IGNORE INTO RequirementSets (RequirementSetId , RequirementSetType)
    VALUES ('PLAYER_HAS_GUILDS_REQUIREMENTS' , 'REQUIREMENTSET_TEST_ALL');
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType)
    VALUES ('REQUIRES_PLAYER_HAS_GUILDS' , 'REQUIREMENT_PLAYER_HAS_CIVIC');
INSERT OR IGNORE INTO RequirementArguments (RequirementId , Name , Value)
    VALUES ('REQUIRES_PLAYER_HAS_GUILDS' , 'CivicType' , 'CIVIC_GUILDS');
INSERT OR IGNORE INTO RequirementSetRequirements (RequirementSetId , RequirementId)
    VALUES ('PLAYER_HAS_GUILDS_REQUIREMENTS' , 'REQUIRES_PLAYER_HAS_GUILDS');
UPDATE Modifiers SET SubjectRequirementSetId='PLAYER_HAS_GUILDS_REQUIREMENTS' WHERE ModifierId='TRAIT_EXTRA_DISTRICT_EACH_CITY';

-- 19/12/25 Barbarossa excluded from hansa chub adjacency, only Ludwig gets it
INSERT INTO ExcludedAdjacencies (TraitType, YieldChangeId) VALUES
    ('TRAIT_LEADER_HOLY_ROMAN_EMPEROR', 'Commerical_Hub_Production');

INSERT INTO Adjacency_YieldChanges (ID, Description, YieldType, YieldChange, TilesRequired, AdjacentDistrict) VALUES
    ('BBG_BARBAROSSA_HANSA_ENCAMPMENT_PROD', 'LOC_BBG_BARBAROSSA_HANSA_ENCAMPMENT_PROD_DESC', 'YIELD_PRODUCTION', 2, 1, 'DISTRICT_ENCAMPMENT');
INSERT INTO District_Adjacencies (DistrictType, YieldChangeId) VALUES
    ('DISTRICT_HANSA', 'BBG_BARBAROSSA_HANSA_ENCAMPMENT_PROD');

-- 14/07/26 Frederic +7 vs barbarians also works vs all Unique units
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
    ('BBG_UNIT_IS_UNIQUE_OR_MINOR', 'REQUIREMENTSET_TEST_ANY');

INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
    ('BBG_UNIT_IS_UNIQUE_OR_MINOR', 'REQUIRES_OPPONENT_IS_MINOR_CIV'),
    ('BBG_UNIT_IS_UNIQUE_OR_MINOR', 'BBG_UTILS_OPPONENT_UNIT_IS_UNIQUE');

UPDATE Modifiers SET SubjectRequirementSetId='BBG_UNIT_IS_UNIQUE_OR_MINOR' WHERE ModifierId='BARBAROSSA_COMBAT_BONUS_VS_CITY_STATES';
    
--==============================================================================================
--******                         10/12/26 BARBAROSSA REWORK                               ******
--==============================================================================================

-- Hansa no longer receives major adjacency from Encampments, but from Holy Sites instead
-- (same adjacency ID kept so Ludwig's exclusion still applies)
UPDATE Adjacency_YieldChanges SET AdjacentDistrict='DISTRICT_HOLY_SITE', Description='LOC_BBG_BARBAROSSA_HANSA_HOLY_SITE_PROD_DESC'
    WHERE ID='BBG_BARBAROSSA_HANSA_ENCAMPMENT_PROD';

-- 14/12/26 each Holy Site gives +1 faith in its City Center per visible resource on the adjacent tiles
-- not an adjacency bonus (not doubled by Scripture), and the resource tiles do not need to be worked
-- the number of resources is stored on the City Center plot by bbg_script.lua (BBG_BARBAROSSA_HOLY_SITE_RESOURCES)
-- city yield modifiers (same as Amani in XP2/Governors.sql): plot yield modifiers are not re-evaluated when a plot property changes
CREATE TABLE BBG_BarbarossaNumbers(Number INT NOT NULL);
INSERT INTO BBG_BarbarossaNumbers VALUES (1),(2),(3),(4),(5),(6);
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES', 'REQUIREMENT_PLOT_PROPERTY_MATCHES' FROM BBG_BarbarossaNumbers;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES', 'PropertyName', 'BBG_BARBAROSSA_HOLY_SITE_RESOURCES' FROM BBG_BarbarossaNumbers;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES', 'PropertyMinimum', Number FROM BBG_BarbarossaNumbers;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES_REQSET', 'REQUIREMENTSET_TEST_ALL' FROM BBG_BarbarossaNumbers;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES_REQSET', 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES' FROM BBG_BarbarossaNumbers;
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_BARBAROSSA_HOLY_SITE_RESOURCE_FAITH_' || Number, 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_CHANGE', 'BBG_PLOT_HAS_' || Number || '_BARBAROSSA_HOLY_SITE_RESOURCES_REQSET' FROM BBG_BarbarossaNumbers;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_BARBAROSSA_HOLY_SITE_RESOURCE_FAITH_' || Number, 'YieldType', 'YIELD_FAITH' FROM BBG_BarbarossaNumbers;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_BARBAROSSA_HOLY_SITE_RESOURCE_FAITH_' || Number, 'Amount', '1' FROM BBG_BarbarossaNumbers;
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_LEADER_HOLY_ROMAN_EMPEROR', 'BBG_BARBAROSSA_HOLY_SITE_RESOURCE_FAITH_' || Number FROM BBG_BarbarossaNumbers;
DROP TABLE BBG_BarbarossaNumbers;

-- New unique unit : Teutonic Knight (from the Black Death scenario), replaces the Man-At-Arms
-- 100 production (online speed), same maintenance as the Man-At-Arms, 48 base combat strength (52 after Political Philosophy)
-- +2 combat strength near an enemy city following your religion ("little crusade")
-- 21/12/26 unlocked with Military Tactics (explicit, does not depend on the Man-At-Arms PrereqTech being updated first)
INSERT INTO Types (Type, Kind) VALUES
    ('UNIT_TEUTONIC_KNIGHT', 'KIND_UNIT'),
    ('TRAIT_CIVILIZATION_UNIT_TEUTONIC_KNIGHT', 'KIND_TRAIT'),
    ('BBG_ABILITY_TEUTONIC_KNIGHT', 'KIND_ABILITY');
INSERT INTO Traits (TraitType, Name) VALUES
    ('TRAIT_CIVILIZATION_UNIT_TEUTONIC_KNIGHT', 'LOC_UNIT_TEUTONIC_KNIGHT_NAME');
INSERT INTO LeaderTraits (LeaderType, TraitType) VALUES
    ('LEADER_BARBAROSSA', 'TRAIT_CIVILIZATION_UNIT_TEUTONIC_KNIGHT');

INSERT INTO Units (UnitType, Name, Description, Cost, Maintenance, BaseMoves, BaseSightRange, ZoneOfControl, Domain, Combat,
        StrategicResource, FormationClass, PromotionClass, AdvisorType, PurchaseYield, MandatoryObsoleteTech, PrereqTech, PrereqCivic, TraitType)
    SELECT 'UNIT_TEUTONIC_KNIGHT', 'LOC_UNIT_TEUTONIC_KNIGHT_NAME', 'LOC_UNIT_TEUTONIC_KNIGHT_DESCRIPTION', 200, Maintenance, BaseMoves, BaseSightRange, ZoneOfControl, Domain, 48,
        StrategicResource, FormationClass, PromotionClass, AdvisorType, PurchaseYield, MandatoryObsoleteTech, 'TECH_MILITARY_TACTICS', PrereqCivic, 'TRAIT_CIVILIZATION_UNIT_TEUTONIC_KNIGHT'
    FROM Units WHERE UnitType='UNIT_MAN_AT_ARMS';
INSERT INTO UnitReplaces (CivUniqueUnitType, ReplacesUnitType) VALUES
    ('UNIT_TEUTONIC_KNIGHT', 'UNIT_MAN_AT_ARMS');
INSERT INTO UnitUpgrades (Unit, UpgradeUnit)
    SELECT 'UNIT_TEUTONIC_KNIGHT', UpgradeUnit FROM UnitUpgrades WHERE Unit='UNIT_MAN_AT_ARMS';
INSERT INTO UnitAiInfos (UnitType, AiType)
    SELECT 'UNIT_TEUTONIC_KNIGHT', AiType FROM UnitAiInfos WHERE UnitType='UNIT_MAN_AT_ARMS';

INSERT INTO Tags (Tag, Vocabulary) VALUES
    ('CLASS_TEUTONIC_KNIGHT', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag)
    SELECT 'UNIT_TEUTONIC_KNIGHT', Tag FROM TypeTags WHERE Type='UNIT_MAN_AT_ARMS';
INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES
    ('UNIT_TEUTONIC_KNIGHT', 'CLASS_TEUTONIC_KNIGHT'),
    ('UNIT_TEUTONIC_KNIGHT', 'CLASS_UNIQUE_UNIT'),
    ('BBG_ABILITY_TEUTONIC_KNIGHT', 'CLASS_TEUTONIC_KNIGHT');

INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
    ('BBG_ABILITY_TEUTONIC_KNIGHT', 'LOC_BBG_ABILITY_TEUTONIC_KNIGHT_NAME', 'LOC_BBG_ABILITY_TEUTONIC_KNIGHT_DESC');
-- 22/12/26 Fix: same structure as Crusade (JUST_WAR_COMBAT_BONUS). REQUIRES_UNIT_NEAR_ENEMY_RELIGIOUS_CITY needs the religion as owner,
-- so the bonus is attached to the unit by the religion instead of being a condition on the unit ability.
-- Given through every follower belief: a religion always has exactly one, so the bonus is never doubled (same as Kongo).
-- The unit ability is only kept to display its description.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
    ('BBG_REQUIRES_UNIT_IS_TEUTONIC_KNIGHT', 'REQUIREMENT_UNIT_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
    ('BBG_REQUIRES_UNIT_IS_TEUTONIC_KNIGHT', 'UnitType', 'UNIT_TEUTONIC_KNIGHT');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_REQSET', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_REQSET', 'BBG_REQUIRES_UNIT_IS_TEUTONIC_KNIGHT'),
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_REQSET', 'REQUIRES_PLAYER_FOUNDED_RELIGION'),
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_REQSET', 'REQUIRES_UNIT_NEAR_ENEMY_RELIGIOUS_CITY');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
    ('BBG_TEUTONIC_KNIGHT_CRUSADE', 'MODIFIER_ALL_UNITS_ATTACH_MODIFIER', 'BBG_TEUTONIC_KNIGHT_CRUSADE_REQSET'),
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_MODIFIER', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('BBG_TEUTONIC_KNIGHT_CRUSADE', 'ModifierId', 'BBG_TEUTONIC_KNIGHT_CRUSADE_MODIFIER'),
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_MODIFIER', 'Amount', 2);
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
    ('BBG_TEUTONIC_KNIGHT_CRUSADE_MODIFIER', 'Preview', 'LOC_BBG_TEUTONIC_KNIGHT_CRUSADE_PREVIEW');
INSERT INTO BeliefModifiers (BeliefType, ModifierID)
    SELECT BeliefType, 'BBG_TEUTONIC_KNIGHT_CRUSADE' FROM Beliefs WHERE BeliefClassType='BELIEF_CLASS_FOLLOWER';
