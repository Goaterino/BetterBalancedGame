------------------------------------------------------------------------------
--	FILE:	 LoadLast.sql
--	AUTHOR:  Pebbleton
--	PURPOSE: must be loaded after all unit changes or other mod changes, very high load order
------------------------------------------------------------------------------
--=======================================================================
--******                          OLIGARCHY                        ******
--=======================================================================

-- 06/07/26 oligarchy rework 
-- 10/12/26 the +4 for melee, anti-cavalry, naval melee, nihang and warrior monks is now a passive ability (granted at Political Philosophy) instead of base strength
-- (lower City Center defense based on melee strength, and City-States units are no longer stronger for the same cost)
-- UPDATE Units SET Combat=Combat+4 WHERE PromotionClass='PROMOTION_CLASS_MELEE';
-- UPDATE Units SET Combat=Combat+4 WHERE PromotionClass='PROMOTION_CLASS_ANTI_CAVALRY';
-- UPDATE Units SET Combat=Combat+4 WHERE PromotionClass='PROMOTION_CLASS_NAVAL_MELEE';
-- UPDATE Units SET Combat=Combat+4 WHERE PromotionClass='PROMOTION_CLASS_NIHANG';
-- UPDATE Units SET Combat=Combat+4 WHERE PromotionClass='PROMOTION_CLASS_MONK';

-- 24/08/26 +4 to ranged attack (immortal) if range is not 0
-- 10/12/26 removed, the passive ability also applies to ranged attacks
-- UPDATE Units SET RangedCombat=RangedCombat+4 WHERE RangedCombat>0 AND PromotionClass='PROMOTION_CLASS_MELEE';

-- 06/07/26 increse units base strength by +4 for all oligarchy units, but add a -4 modifier until philosophy is unlocked
-- 10/12/26 removed : replaced by the passive +4 ability below

-- 10/12/26 passive +4 for melee, anti-cavalry, naval melee, nihang and warrior monks once Political Philosophy is unlocked
INSERT INTO Tags (Tag, Vocabulary) VALUES
    ('CLASS_BBG_NIHANG', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag)
    SELECT UnitType, 'CLASS_BBG_NIHANG' FROM Units WHERE PromotionClass='PROMOTION_CLASS_NIHANG';
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'BBG_UTILS_PLAYER_HAS_CIVIC_POLITICAL_PHILOSOPHY_REQSET');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH', 'Amount', '4');
INSERT INTO ModifierStrings (ModifierId , Context , Text) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH', 'Preview', 'LOC_BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY_DESC');
INSERT INTO Types (Type, Kind) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'CLASS_MELEE'),
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'CLASS_ANTI_CAVALRY'),
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'CLASS_NAVAL_MELEE'),
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'CLASS_WARRIOR_MONK'),
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'CLASS_BBG_NIHANG');
-- Taino UU (recon, BBG Expanded) also gets the passive +4
INSERT INTO Tags (Tag, Vocabulary) VALUES
    ('CLASS_BBG_POLITICAL_PHILOSOPHY_STRENGTH', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag)
    SELECT UnitType, 'CLASS_BBG_POLITICAL_PHILOSOPHY_STRENGTH' FROM Units WHERE UnitType='UNIT_CVS_TAINO_UU';
INSERT INTO TypeTags (Type, Tag) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'CLASS_BBG_POLITICAL_PHILOSOPHY_STRENGTH');
INSERT INTO UnitAbilities(UnitAbilityType, Name, Description) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'LOC_BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY_NAME', 'LOC_BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY_DESC');
INSERT INTO UnitAbilityModifiers(UnitAbilityType, ModifierId) VALUES
    ('BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH_ABILITY', 'BBG_POLITICAL_PHILOSOPHY_UNIT_STRENGTH');

UPDATE Civics SET Description='LOC_CIVIC_POLITICAL_PHILOSOPHY_DESCRIPTION' WHERE CivicType='CIVIC_POLITICAL_PHILOSOPHY';


--=======================================================================
--******                          WONDERS                          ******
--=======================================================================
--need to run after bbm as this is an update and not and insert
-- 14/07/26 Lac Victoria : +1 food
DELETE FROM Feature_YieldChanges WHERE FeatureType='FEATURE_LAKE_VICTORIA' AND YieldType='YIELD_FOOD';
INSERT INTO Feature_YieldChanges(FeatureType, YieldType, YieldChange) VALUES
	('FEATURE_LAKE_VICTORIA', 'YIELD_FOOD', 3);