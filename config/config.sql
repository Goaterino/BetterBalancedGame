------------------------------------------------------------------------------
--	FILE:	 config.sql
--	AUTHOR:  iElden, D. / Jack The Narrator
--	PURPOSE: Config Database adjustment for front-end
------------------------------------------------------------------------------
--==============================================================================================
--******								ADDITIONAL CONFIG								******
--==============================================================================================

UPDATE Parameters SET Visible=0 WHERE Key2 IN ('RULESET_STANDARD', 'RULESET_EXPANSION_1', 'RULESET_EXPANSION_2') AND ConfigurationId='GAME_NO_BARBARIANS';

DELETE FROM PlayerItems WHERE Type='UNIT_ENGLISH_SEADOG' AND LeaderType IS NOT 'LEADER_ELIZABETH';
-- 23/12/26 Tun Perak (BBG Expanded) loses his unique unit
DELETE FROM PlayerItems WHERE Type='UNIT_CVS_TUN_PERAK_UU';

-- 13/12/26 Teutonic Knight (Barbarossa UU, sql/Base/Germany.sql) shown in Barbarossa's leader description, like the Hetairoi for Alexander
INSERT INTO PlayerItems (Domain, CivilizationType, LeaderType, Type, Icon, Name, Description, SortIndex)
    SELECT Domain, CivilizationType, LeaderType, 'UNIT_TEUTONIC_KNIGHT', 'ICON_UNIT_TEUTONIC_KNIGHT', 'LOC_UNIT_TEUTONIC_KNIGHT_NAME', 'LOC_UNIT_TEUTONIC_KNIGHT_DESCRIPTION', 15
    FROM PlayerItems WHERE LeaderType='LEADER_BARBAROSSA' AND Type='UNIT_GERMAN_UBOAT';
