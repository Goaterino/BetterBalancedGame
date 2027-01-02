-- ========================================================================
-- =                            ICELAND                                   =
-- ========================================================================
-- 23/12/26 The bonuses below replace all the original ones.
-- Every insert is guarded : the civ can be missing, or Ingolfur not playable, while this file is loaded.

-- ==========================================================
-- =                     START BIAS                         =
-- ==========================================================
-- Negative biases are in Iceland_BBM.sql (table only in bbm)
DELETE FROM StartBiasTerrains WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
DELETE FROM StartBiasFeatures WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
DELETE FROM StartBiasResources WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
DELETE FROM StartBiasRivers WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
INSERT INTO StartBiasFeatures (CivilizationType, FeatureType, Tier)
    SELECT CivilizationType, 'FEATURE_FOREST', 4 FROM Civilizations WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';

-- ==========================================================
-- =                       TRAITS                           =
-- ==========================================================
-- The original traits are taken away from the leader and the civ, not only emptied : the lua scripts of BBG Expanded
-- (district production, Great Writer points, Lawspeakers) look for the owners of these traits and stop if there is none.
DELETE FROM TraitModifiers WHERE TraitType IN ('TRAIT_LEADER_SUK_BOOK_OF_SETTLEMENTS', 'TRAIT_CIVILIZATION_SUK_SAGAS_OF_THE_ICELANDERS');
DELETE FROM LeaderTraits WHERE TraitType='TRAIT_LEADER_SUK_BOOK_OF_SETTLEMENTS';
DELETE FROM CivilizationTraits WHERE TraitType IN ('TRAIT_CIVILIZATION_SUK_SAGAS_OF_THE_ICELANDERS', 'TRAIT_CIVILIZATION_UNIT_SUK_LAWSPEAKER');

INSERT INTO Types (Type, Kind)
    SELECT 'TRAIT_LEADER_BBG_LANDNAMABOK', 'KIND_TRAIT' FROM Leaders WHERE LeaderType='LEADER_SUK_INGOLFUR';
INSERT INTO Types (Type, Kind)
    SELECT 'TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS', 'KIND_TRAIT' FROM Civilizations WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
INSERT INTO Traits (TraitType, Name, Description)
    SELECT Type, 'LOC_TRAIT_LEADER_SUK_BOOK_OF_SETTLEMENTS_NAME', 'LOC_TRAIT_LEADER_SUK_BOOK_OF_SETTLEMENTS_XP2_DESCRIPTION'
    FROM Types WHERE Type='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO Traits (TraitType, Name, Description)
    SELECT Type, 'LOC_TRAIT_CIVILIZATION_SUK_SAGAS_OF_THE_ICELANDERS_NAME', 'LOC_TRAIT_CIVILIZATION_SUK_SAGAS_OF_THE_ICELANDERS_DESCRIPTION_XP2'
    FROM Types WHERE Type='TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS';
INSERT INTO LeaderTraits (LeaderType, TraitType)
    SELECT 'LEADER_SUK_INGOLFUR', TraitType FROM Traits WHERE TraitType='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO CivilizationTraits (CivilizationType, TraitType)
    SELECT 'CIVILIZATION_SUK_ICELAND', TraitType FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS';

-- ==========================================================
-- =                 INGOLFUR : LANDNAMABOK                 =
-- ==========================================================
-- Breathtaking tiles : +1 production on unimproved tiles at mysticism, on all tiles at humanism
-- 01/01/27 Was on all tiles at mysticism. A single modifier, not cumulative : breathtaking AND (mysticism OR humanism) AND (unimproved OR humanism) AND (not city center OR humanism)
-- The city center counts as an improved tile
-- Mysticism is not a prerequisite of humanism
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_ICELAND_PLOT_BREATHTAKING_REQUIREMENT', 'REQUIREMENT_PLOT_IS_APPEAL_BETWEEN'
    FROM Traits WHERE TraitType='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT RequirementId, 'MinimumAppeal', 4 FROM Requirements WHERE RequirementId='BBG_ICELAND_PLOT_BREATHTAKING_REQUIREMENT';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQSET', 'REQUIREMENTSET_TEST_ANY'
    FROM Traits WHERE TraitType='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT s.RequirementSetId, r.RequirementId FROM RequirementSets s JOIN Requirements r
    WHERE s.RequirementSetId='BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQSET'
    AND r.RequirementId IN ('BBG_UTILS_PLAYER_HAS_CIVIC_MYSTICISM_REQUIREMENT', 'BBG_UTILS_PLAYER_HAS_CIVIC_HUMANISM_REQUIREMENT');
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQUIREMENT', 'REQUIREMENT_REQUIREMENTSET_IS_MET'
    FROM RequirementSets WHERE RequirementSetId='BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQSET';
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT RequirementId, 'RequirementSetId', 'BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQSET' FROM Requirements WHERE RequirementId='BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQUIREMENT';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQSET', 'REQUIREMENTSET_TEST_ANY'
    FROM Traits WHERE TraitType='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT s.RequirementSetId, r.RequirementId FROM RequirementSets s JOIN Requirements r
    WHERE s.RequirementSetId='BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQSET'
    AND r.RequirementId IN ('REQUIRES_PLOT_HAS_NO_IMPROVEMENT', 'BBG_UTILS_PLAYER_HAS_CIVIC_HUMANISM_REQUIREMENT');
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQUIREMENT', 'REQUIREMENT_REQUIREMENTSET_IS_MET'
    FROM RequirementSets WHERE RequirementSetId='BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQSET';
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT RequirementId, 'RequirementSetId', 'BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQSET' FROM Requirements WHERE RequirementId='BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQUIREMENT';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQSET', 'REQUIREMENTSET_TEST_ANY'
    FROM Traits WHERE TraitType='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT s.RequirementSetId, r.RequirementId FROM RequirementSets s JOIN Requirements r
    WHERE s.RequirementSetId='BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQSET'
    AND r.RequirementId IN ('BBG_REQUIRES_DISTRICT_IS_NOT_CITY_CENTER', 'BBG_UTILS_PLAYER_HAS_CIVIC_HUMANISM_REQUIREMENT');
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQUIREMENT', 'REQUIREMENT_REQUIREMENTSET_IS_MET'
    FROM RequirementSets WHERE RequirementSetId='BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQSET';
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT RequirementId, 'RequirementSetId', 'BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQSET' FROM Requirements WHERE RequirementId='BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQUIREMENT';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_ICELAND_BREATHTAKING_PRODUCTION_REQSET', 'REQUIREMENTSET_TEST_ALL'
    FROM Traits WHERE TraitType='TRAIT_LEADER_BBG_LANDNAMABOK';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT s.RequirementSetId, r.RequirementId FROM RequirementSets s JOIN Requirements r
    WHERE s.RequirementSetId='BBG_ICELAND_BREATHTAKING_PRODUCTION_REQSET'
    AND r.RequirementId IN ('BBG_ICELAND_PLOT_BREATHTAKING_REQUIREMENT', 'BBG_ICELAND_MYSTICISM_OR_HUMANISM_REQUIREMENT', 'BBG_ICELAND_UNIMPROVED_OR_HUMANISM_REQUIREMENT', 'BBG_ICELAND_NOT_CITY_CENTER_OR_HUMANISM_REQUIREMENT');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_ICELAND_BREATHTAKING_PRODUCTION', 'MODIFIER_PLAYER_ADJUST_PLOT_YIELD', RequirementSetId
    FROM RequirementSets WHERE RequirementSetId='BBG_ICELAND_BREATHTAKING_PRODUCTION_REQSET';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'YieldType', 'YIELD_PRODUCTION' FROM Modifiers WHERE ModifierId='BBG_ICELAND_BREATHTAKING_PRODUCTION';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 1 FROM Modifiers WHERE ModifierId='BBG_ICELAND_BREATHTAKING_PRODUCTION';
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_LEADER_BBG_LANDNAMABOK', ModifierId FROM Modifiers WHERE ModifierId='BBG_ICELAND_BREATHTAKING_PRODUCTION';

-- ==========================================================
-- =            ICELAND : SAGAS OF THE ICELANDERS           =
-- ==========================================================
-- The Preserve comes from a DLC, its bonuses are also guarded by the district and its buildings.

-- +33% production toward the Preserve and its buildings
-- 26/12/26 Buildings included, replaces the faith purchase and the 25% discount at feudalism
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_ICELAND_PRESERVE_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ADJUST_DISTRICT_PRODUCTION'
    FROM Districts WHERE DistrictType='DISTRICT_PRESERVE'
    AND EXISTS (SELECT 1 FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'DistrictType', 'DISTRICT_PRESERVE' FROM Modifiers WHERE ModifierId='BBG_ICELAND_PRESERVE_PRODUCTION';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 33 FROM Modifiers WHERE ModifierId='BBG_ICELAND_PRESERVE_PRODUCTION';
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_ICELAND_PRESERVE_BUILDINGS_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ADJUST_BUILDING_PRODUCTION'
    FROM Districts WHERE DistrictType='DISTRICT_PRESERVE'
    AND EXISTS (SELECT 1 FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'DistrictType', 'DISTRICT_PRESERVE' FROM Modifiers WHERE ModifierId='BBG_ICELAND_PRESERVE_BUILDINGS_PRODUCTION';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 33 FROM Modifiers WHERE ModifierId='BBG_ICELAND_PRESERVE_BUILDINGS_PRODUCTION';

-- +1 appeal on all the tiles of cities with a Grove or a Sanctuary : a single modifier, not cumulative
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_ICELAND_CITY_HAS_GROVE_OR_SANCTUARY_REQSET', 'REQUIREMENTSET_TEST_ANY'
    FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS'
    AND EXISTS (SELECT 1 FROM Requirements WHERE RequirementId='BBG_UTILS_CITY_HAS_BUILDING_GROVE_REQUIREMENT')
    AND EXISTS (SELECT 1 FROM Requirements WHERE RequirementId='BBG_UTILS_CITY_HAS_BUILDING_SANCTUARY_REQUIREMENT');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT s.RequirementSetId, r.RequirementId FROM RequirementSets s JOIN Requirements r
    WHERE s.RequirementSetId='BBG_ICELAND_CITY_HAS_GROVE_OR_SANCTUARY_REQSET'
    AND r.RequirementId IN ('BBG_UTILS_CITY_HAS_BUILDING_GROVE_REQUIREMENT', 'BBG_UTILS_CITY_HAS_BUILDING_SANCTUARY_REQUIREMENT');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_ICELAND_PRESERVE_BUILDINGS_APPEAL', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_APPEAL', RequirementSetId
    FROM RequirementSets WHERE RequirementSetId='BBG_ICELAND_CITY_HAS_GROVE_OR_SANCTUARY_REQSET';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 1 FROM Modifiers WHERE ModifierId='BBG_ICELAND_PRESERVE_BUILDINGS_APPEAL';

-- Builders can plant woods at medieval faires (same as Teddy Bull Moose). The modifier type comes from the Vietnam DLC.
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_ICELAND_PLANT_MEDIEVAL_WOODS', ModifierType
    FROM DynamicModifiers WHERE ModifierType='MODIFIER_PLAYER_ADJUST_FEATURE_UNLOCK'
    AND EXISTS (SELECT 1 FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'FeatureType', 'FEATURE_FOREST' FROM Modifiers WHERE ModifierId='BBG_ICELAND_PLANT_MEDIEVAL_WOODS';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'CivicType', 'CIVIC_MEDIEVAL_FAIRES' FROM Modifiers WHERE ModifierId='BBG_ICELAND_PLANT_MEDIEVAL_WOODS';

INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_CIVILIZATION_BBG_SAGAS_OF_THE_ICELANDERS', ModifierId FROM Modifiers WHERE ModifierId IN (
        'BBG_ICELAND_PRESERVE_PRODUCTION',
        'BBG_ICELAND_PRESERVE_BUILDINGS_PRODUCTION',
        'BBG_ICELAND_PRESERVE_BUILDINGS_APPEAL',
        'BBG_ICELAND_PLANT_MEDIEVAL_WOODS');

-- ==========================================================
-- =                      TORFBAEIR                         =
-- ==========================================================
-- Housing (3/4/5), food and production (1/2/3) depending on appeal are already the original values.
-- Placement next to the city center : ui/bbg_adjacentdistrict.lua
-- Same cost as the Bath (original copies the Bath before BBG changes it), no appeal bonus for adjacent tiles
UPDATE Districts SET Cost=20, Appeal=0 WHERE DistrictType='DISTRICT_SUK_TORFBAEIR';
-- Standard adjacency for Industrial Zones (+1 production per Torfbaeir)
INSERT INTO Adjacency_YieldChanges (ID, Description, YieldType, YieldChange, TilesRequired, AdjacentDistrict)
    SELECT 'BBG_TORFBAEIR_IZ_PRODUCTION', 'LOC_BBG_TORFBAEIR_IZ_PRODUCTION_DESC', 'YIELD_PRODUCTION', 1, 1, DistrictType
    FROM Districts WHERE DistrictType='DISTRICT_SUK_TORFBAEIR';
INSERT INTO District_Adjacencies (DistrictType, YieldChangeId)
    SELECT 'DISTRICT_INDUSTRIAL_ZONE', ID FROM Adjacency_YieldChanges WHERE ID='BBG_TORFBAEIR_IZ_PRODUCTION';

-- ==========================================================
-- =                      LAWSPEAKER                        =
-- ==========================================================
-- No one owns its trait anymore (see TRAITS) and it can't be trained. The unit and its Great Person class stay in the database
-- because the lua scripts of BBG Expanded read them when loading : only the Civilopedia pages are hidden.
UPDATE Units SET CanTrain=0 WHERE UnitType='UNIT_SUK_LAWSPEAKER';
INSERT INTO CivilopediaPageExcludes (SectionId, PageId)
    SELECT 'UNITS', UnitType FROM Units WHERE UnitType='UNIT_SUK_LAWSPEAKER';
INSERT INTO CivilopediaPageExcludes (SectionId, PageId)
    SELECT 'GREATPEOPLE', GreatPersonIndividualType FROM GreatPersonIndividuals WHERE GreatPersonClassType='GREAT_PERSON_CLASS_SUK_LAWSPEAKER';
INSERT INTO CivilopediaPageGroupExcludes (SectionId, PageGroupId)
    SELECT 'GREATPEOPLE', GreatPersonClassType FROM GreatPersonClasses WHERE GreatPersonClassType='GREAT_PERSON_CLASS_SUK_LAWSPEAKER';

-- ==========================================================
-- =                       HUSCARL                          =
-- ==========================================================
-- Replaces the Warrior (same stats, cost and upgrade), +5 when not adjacent to another Huscarl. Model and icons : BBG Expanded, Europe/IcelandHuscarl
INSERT INTO Types (Type, Kind)
    SELECT 'TRAIT_CIVILIZATION_UNIT_BBG_HUSCARL', 'KIND_TRAIT' FROM Civilizations WHERE CivilizationType='CIVILIZATION_SUK_ICELAND';
INSERT INTO Traits (TraitType, Name)
    SELECT Type, 'LOC_UNIT_BBG_HUSCARL_NAME' FROM Types WHERE Type='TRAIT_CIVILIZATION_UNIT_BBG_HUSCARL';
INSERT INTO CivilizationTraits (CivilizationType, TraitType)
    SELECT 'CIVILIZATION_SUK_ICELAND', TraitType FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_UNIT_BBG_HUSCARL';

INSERT INTO Types (Type, Kind)
    SELECT 'UNIT_BBG_HUSCARL', 'KIND_UNIT' FROM Traits WHERE TraitType='TRAIT_CIVILIZATION_UNIT_BBG_HUSCARL';
INSERT INTO Units (UnitType, Name, Description, TraitType, BaseSightRange, BaseMoves, Combat, Domain, FormationClass, Cost, CostProgressionModel, CostProgressionParam1,
        Maintenance, CanCapture, CanRetreatWhenCaptured, CanTrain, PromotionClass, InitialLevel, PrereqTech, PrereqCivic, StrategicResource, PurchaseYield, MustPurchase,
        ZoneOfControl, PseudoYieldType, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, CanEarnExperience)
    SELECT 'UNIT_BBG_HUSCARL', 'LOC_UNIT_BBG_HUSCARL_NAME', 'LOC_UNIT_BBG_HUSCARL_DESCRIPTION', 'TRAIT_CIVILIZATION_UNIT_BBG_HUSCARL', BaseSightRange, BaseMoves, Combat, Domain, FormationClass, Cost, CostProgressionModel, CostProgressionParam1,
        Maintenance, CanCapture, CanRetreatWhenCaptured, CanTrain, PromotionClass, InitialLevel, PrereqTech, PrereqCivic, StrategicResource, PurchaseYield, MustPurchase,
        ZoneOfControl, PseudoYieldType, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, CanEarnExperience
    FROM Units WHERE UnitType='UNIT_WARRIOR'
    AND EXISTS (SELECT 1 FROM Types WHERE Type='UNIT_BBG_HUSCARL');
INSERT INTO UnitReplaces (CivUniqueUnitType, ReplacesUnitType)
    SELECT UnitType, 'UNIT_WARRIOR' FROM Units WHERE UnitType='UNIT_BBG_HUSCARL';
INSERT INTO UnitUpgrades (Unit, UpgradeUnit)
    SELECT 'UNIT_BBG_HUSCARL', UpgradeUnit FROM UnitUpgrades WHERE Unit='UNIT_WARRIOR'
    AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_BBG_HUSCARL');
INSERT INTO UnitAiInfos (UnitType, AiType)
    SELECT 'UNIT_BBG_HUSCARL', AiType FROM UnitAiInfos WHERE UnitType='UNIT_WARRIOR'
    AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_BBG_HUSCARL');

INSERT INTO Types (Type, Kind)
    SELECT 'ABILITY_BBG_HUSCARL', 'KIND_ABILITY' FROM Units WHERE UnitType='UNIT_BBG_HUSCARL';
INSERT INTO Tags (Tag, Vocabulary)
    SELECT 'CLASS_BBG_HUSCARL', 'ABILITY_CLASS' FROM Units WHERE UnitType='UNIT_BBG_HUSCARL';
-- Tags of the Warrior, plus the unique unit one (sql/_utils.sql is loaded before this file)
INSERT INTO TypeTags (Type, Tag)
    SELECT 'UNIT_BBG_HUSCARL', Tag FROM TypeTags WHERE Type='UNIT_WARRIOR'
    AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_BBG_HUSCARL');
INSERT INTO TypeTags (Type, Tag)
    SELECT 'UNIT_BBG_HUSCARL', Tag FROM Tags WHERE Tag IN ('CLASS_BBG_HUSCARL', 'CLASS_UNIQUE_UNIT')
    AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_BBG_HUSCARL');
INSERT INTO TypeTags (Type, Tag)
    SELECT 'ABILITY_BBG_HUSCARL', Tag FROM Tags WHERE Tag='CLASS_BBG_HUSCARL';

INSERT INTO UnitAbilities (UnitAbilityType, Name, Description)
    SELECT Type, 'LOC_ABILITY_BBG_HUSCARL_NAME', 'LOC_ABILITY_BBG_HUSCARL_DESCRIPTION' FROM Types WHERE Type='ABILITY_BBG_HUSCARL';
INSERT INTO Requirements (RequirementId, RequirementType, Inverse)
    SELECT 'BBG_HUSCARL_IS_NOT_ADJACENT_REQUIREMENT', 'REQUIREMENT_PLOT_ADJACENT_FRIENDLY_UNIT_TAG_MATCHES', 1
    FROM UnitAbilities WHERE UnitAbilityType='ABILITY_BBG_HUSCARL';
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT RequirementId, 'Tag', 'CLASS_BBG_HUSCARL' FROM Requirements WHERE RequirementId='BBG_HUSCARL_IS_NOT_ADJACENT_REQUIREMENT';
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT RequirementId, 'IncludeCenter', 0 FROM Requirements WHERE RequirementId='BBG_HUSCARL_IS_NOT_ADJACENT_REQUIREMENT';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_HUSCARL_IS_NOT_ADJACENT_REQSET', 'REQUIREMENTSET_TEST_ALL' FROM Requirements WHERE RequirementId='BBG_HUSCARL_IS_NOT_ADJACENT_REQUIREMENT';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT RequirementSetId, 'BBG_HUSCARL_IS_NOT_ADJACENT_REQUIREMENT' FROM RequirementSets WHERE RequirementSetId='BBG_HUSCARL_IS_NOT_ADJACENT_REQSET';
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_HUSCARL_CS_NOT_ADJACENT', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', RequirementSetId FROM RequirementSets WHERE RequirementSetId='BBG_HUSCARL_IS_NOT_ADJACENT_REQSET';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT ModifierId, 'Amount', 5 FROM Modifiers WHERE ModifierId='BBG_HUSCARL_CS_NOT_ADJACENT';
INSERT INTO ModifierStrings (ModifierId, Context, Text)
    SELECT ModifierId, 'Preview', 'LOC_BBG_HUSCARL_CS_NOT_ADJACENT_DESC' FROM Modifiers WHERE ModifierId='BBG_HUSCARL_CS_NOT_ADJACENT';
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
    SELECT 'ABILITY_BBG_HUSCARL', ModifierId FROM Modifiers WHERE ModifierId='BBG_HUSCARL_CS_NOT_ADJACENT';
-- Historic moment of the first unique unit : same illustration as the Berserker
INSERT INTO MomentIllustrations (MomentIllustrationType, MomentDataType, GameDataType, Texture)
    SELECT MomentIllustrationType, MomentDataType, 'UNIT_BBG_HUSCARL', Texture FROM MomentIllustrations
    WHERE MomentIllustrationType='MOMENT_ILLUSTRATION_UNIQUE_UNIT' AND MomentDataType='MOMENT_DATA_UNIT' AND GameDataType='UNIT_NORWEGIAN_BERSERKER'
    AND EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_BBG_HUSCARL');
