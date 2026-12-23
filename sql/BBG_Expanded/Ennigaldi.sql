-- ========================================================================
-- =                           ENNIGALDI                                  =
-- ========================================================================

-- 23/12/26 Buildings of a type already present in the empire cost 20% less Production
-- Replaces the whole original ability, the discount itself is in lua/BBG_Expanded/Ennigaldi.lua
DELETE FROM TraitModifiers WHERE TraitType='TRAIT_LEADER_MER_ENNIGALDI_ABILITY';

-- One modifier per discounted building, attached by lua to complete it. The lua scripts also use this list as the eligible buildings.
INSERT INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent)
    SELECT 'BBG_ENNIGALDI_GRANT_' || BuildingType, 'MODIFIER_SINGLE_CITY_GRANT_BUILDING_IN_CITY_IGNORE', 1, 1
    FROM Buildings
    WHERE IsWonder=0 AND MustPurchase=0 AND InternalOnly=0 AND Cost>0 AND BuildingType!='BUILDING_PALACE';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_ENNIGALDI_GRANT_' || BuildingType, 'BuildingType', BuildingType
    FROM Buildings
    WHERE IsWonder=0 AND MustPurchase=0 AND InternalOnly=0 AND Cost>0 AND BuildingType!='BUILDING_PALACE';
