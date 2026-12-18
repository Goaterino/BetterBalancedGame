--=========
--Mongolia
--=========
-- 23/04/2021 : Fixed by Firaxis
-- INSERT OR IGNORE INTO TypeTags VALUES ('ABILITY_GENGHIS_KHAN_CAVALRY_BONUS', 'CLASS_MONGOLIAN_KESHIG');
-- No longer receives +1 diplo visibility for trading post
DELETE FROM TraitModifiers WHERE ModifierId='TRAIT_TRADING_POST_DIPLO_VISIBILITY';
DELETE FROM DiplomaticVisibilitySources WHERE VisibilitySourceType='SOURCE_TRADING_POST_TRAIT';
DELETE FROM DiplomaticVisibilitySources_XP1 WHERE VisibilitySourceType='SOURCE_TRADING_POST_TRAIT';
DELETE FROM ModifierArguments WHERE ModifierId='TRAIT_TRADING_POST_DIPLO_VISIBILITY';
DELETE FROM Modifiers WHERE ModifierId='TRAIT_TRADING_POST_DIPLO_VISIBILITY';
-- Keshig
UPDATE Units SET RangedCombat=40, Cost=180 WHERE UnitType='UNIT_MONGOLIAN_KESHIG';

INSERT OR IGNORE INTO RequirementSetRequirements VALUES
    ('BUILDING_IS_BARRACKS_STABLE_MILITARITIC_CITY_STATE', 'REQUIRES_CITY_HAS_ORDU_BBG');
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
    ('REQUIRES_CITY_HAS_ORDU_BBG', 'REQUIREMENT_CITY_HAS_BUILDING');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
    ('REQUIRES_CITY_HAS_ORDU_BBG', 'BuildingType', 'BUILDING_ORDU');

-- 30/09/24 Ordu cost 45 prod (online)
UPDATE Buildings SET Cost=90 WHERE BuildingType='BUILDING_ORDU';

UPDATE Building_YieldChanges SET YieldChange=2 WHERE BuildingType='BUILDING_ORDU';


-- 08/04/25 Ordu movement now only works if unit starts turn on flat terrain
-- 16/03/26 revert
--UPDATE Modifiers SET SubjectRequirementSetId='BBG_PLOT_IS_FLAT' WHERE ModifierId='ORDU_ADJUST_MOVEMENT';

-- 19/12/25 Genghis' bonuses no longer work for heavy cav
DELETE FROM TypeTags WHERE Tag='CLASS_HEAVY_CAVALRY' AND Type IN ('ABILITY_GENGHIS_KHAN_CAVALRY_BONUS', 'ABILITY_GENGHIS_KHAN_CAVALRY_CAPTURE_CAVALRY');

--19/04/26 Genghis' bonuses no longer work for heavy cav -- fix 
DELETE FROM RequirementSetRequirements WHERE RequirementId='UNIT_IS_HEAVY_CAVALRY' AND RequirementSetId ='REQUIREMENTS_UNIT_IS_MONGOLIAN_CAVALRY';


-- 04/07/26 Military Engineers require barracks or stable, moved to engineering
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding)
    VALUES ('UNIT_MILITARY_ENGINEER', 'BUILDING_ORDU');
-- 10/12/26 Genghis cavalry bonus +3 -> +1, +2 from the Medieval era, +3 from the Industrial era
UPDATE ModifierArguments SET Value=1 WHERE ModifierId='GENGHIS_KHAN_CAVALRY_BONUS' AND Name='Amount';
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId) VALUES
    ('BBG_GENGHIS_KHAN_CAVALRY_BONUS_MEDIEVAL', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'BBG_PLAYER_IS_IN_ERA_MEDIEVAL_REQUIREMENTS'),
    ('BBG_GENGHIS_KHAN_CAVALRY_BONUS_INDUSTRIAL', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'BBG_PLAYER_IS_IN_ERA_INDUSTRIAL_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('BBG_GENGHIS_KHAN_CAVALRY_BONUS_MEDIEVAL', 'Amount', 1),
    ('BBG_GENGHIS_KHAN_CAVALRY_BONUS_INDUSTRIAL', 'Amount', 1);
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
    ('BBG_GENGHIS_KHAN_CAVALRY_BONUS_MEDIEVAL', 'Preview', 'LOC_BBG_GENGHIS_KHAN_CAVALRY_BONUS_ERA_PREVIEW'),
    ('BBG_GENGHIS_KHAN_CAVALRY_BONUS_INDUSTRIAL', 'Preview', 'LOC_BBG_GENGHIS_KHAN_CAVALRY_BONUS_ERA_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
    ('ABILITY_GENGHIS_KHAN_CAVALRY_BONUS', 'BBG_GENGHIS_KHAN_CAVALRY_BONUS_MEDIEVAL'),
    ('ABILITY_GENGHIS_KHAN_CAVALRY_BONUS', 'BBG_GENGHIS_KHAN_CAVALRY_BONUS_INDUSTRIAL');
