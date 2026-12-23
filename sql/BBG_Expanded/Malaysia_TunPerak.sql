-- ========================================================================
-- =                       MALAYSIA - TUN PERAK                           =
-- ========================================================================
-- Every INSERT is guarded: this file is also loaded when the leader is absent.

-- ------------------------------------------------------------------------
-- Remove the original bonuses
-- ------------------------------------------------------------------------
DELETE FROM TraitModifiers WHERE ModifierId='MODIFIER_CVS_TUN_PERAK_UA_GOV_SLOT';
DELETE FROM PolicyModifiers WHERE ModifierId='MODIFIER_CVS_TUN_PERAK_UA_POLICY_FAVOR';

-- Pesilat: nobody owns its trait anymore, and the Swordsman is buildable again
DELETE FROM LeaderTraits WHERE LeaderType='LEADER_CVS_TUN_PERAK' AND TraitType='TRAIT_LEADER_CVS_TUN_PERAK_UU';
DELETE FROM UnitReplaces WHERE CivUniqueUnitType='UNIT_CVS_TUN_PERAK_UU';
INSERT OR REPLACE INTO CivilopediaPageExcludes (SectionId, PageId)
    SELECT 'UNITS', 'UNIT_CVS_TUN_PERAK_UU'
    WHERE EXISTS (SELECT 1 FROM Units WHERE UnitType='UNIT_CVS_TUN_PERAK_UU');

-- ------------------------------------------------------------------------
-- Kingmaker: one economic slot of each government becomes a wildcard slot
-- ------------------------------------------------------------------------
-- No ReplacesAll argument: only one slot is converted.
INSERT INTO Modifiers (ModifierId, ModifierType)
    SELECT 'BBG_TUN_PERAK_ECONOMIC_SLOT_TO_WILDCARD', 'MODIFIER_PLAYER_CULTURE_REPLACE_GOVERNMENT_SLOTS'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_TUN_PERAK_ECONOMIC_SLOT_TO_WILDCARD', 'ReplacedGovernmentSlotType', 'SLOT_ECONOMIC'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_TUN_PERAK_ECONOMIC_SLOT_TO_WILDCARD', 'AddedGovernmentSlotType', 'SLOT_WILDCARD'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO TraitModifiers (TraitType, ModifierId)
    SELECT 'TRAIT_LEADER_CVS_TUN_PERAK_UA', 'BBG_TUN_PERAK_ECONOMIC_SLOT_TO_WILDCARD'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');

-- ------------------------------------------------------------------------
-- Kingmaker: +1 favor and +5 influence per turn for each active legacy card
-- ------------------------------------------------------------------------
INSERT INTO Requirements (RequirementId, RequirementType)
    SELECT 'BBG_TUN_PERAK_IS_LEADER_REQUIREMENT', 'REQUIREMENT_PLAYER_LEADER_TYPE_MATCHES'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
    SELECT 'BBG_TUN_PERAK_IS_LEADER_REQUIREMENT', 'LeaderType', 'LEADER_CVS_TUN_PERAK'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
    SELECT 'BBG_TUN_PERAK_IS_LEADER_REQSET', 'REQUIREMENTSET_TEST_ALL'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
    SELECT 'BBG_TUN_PERAK_IS_LEADER_REQSET', 'BBG_TUN_PERAK_IS_LEADER_REQUIREMENT'
    WHERE EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');

-- One pair of modifiers per card, ex: BBG_TUN_PERAK_FAVOR_POLICY_GOV_AUTOCRACY
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_TUN_PERAK_FAVOR_' || PolicyType, 'MODIFIER_PLAYER_ADJUST_EXTRA_FAVOR_PER_TURN', 'BBG_TUN_PERAK_IS_LEADER_REQSET' FROM Policies
    WHERE substr(PolicyType, 1, 11)='POLICY_GOV_' AND EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
    SELECT 'BBG_TUN_PERAK_INFLUENCE_' || PolicyType, 'MODIFIER_PLAYER_ADJUST_INFLUENCE_POINTS_PER_TURN', 'BBG_TUN_PERAK_IS_LEADER_REQSET' FROM Policies
    WHERE substr(PolicyType, 1, 11)='POLICY_GOV_' AND EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_TUN_PERAK_FAVOR_' || PolicyType, 'Amount', 1 FROM Policies
    WHERE substr(PolicyType, 1, 11)='POLICY_GOV_' AND EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
    SELECT 'BBG_TUN_PERAK_INFLUENCE_' || PolicyType, 'Amount', 5 FROM Policies
    WHERE substr(PolicyType, 1, 11)='POLICY_GOV_' AND EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO PolicyModifiers (PolicyType, ModifierId)
    SELECT PolicyType, 'BBG_TUN_PERAK_FAVOR_' || PolicyType FROM Policies
    WHERE substr(PolicyType, 1, 11)='POLICY_GOV_' AND EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
INSERT INTO PolicyModifiers (PolicyType, ModifierId)
    SELECT PolicyType, 'BBG_TUN_PERAK_INFLUENCE_' || PolicyType FROM Policies
    WHERE substr(PolicyType, 1, 11)='POLICY_GOV_' AND EXISTS (SELECT 1 FROM Leaders WHERE LeaderType='LEADER_CVS_TUN_PERAK');
