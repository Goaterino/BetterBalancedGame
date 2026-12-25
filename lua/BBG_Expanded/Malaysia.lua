-- Malaysia: envoys received from a city-state quest are doubled if another civilization is its suzerain.
-- No synchronous event tells that a quest is completed. The active quests are remembered in player properties:
-- when an envoy arrives while a remembered quest is no longer active, this envoy is the reward of the quest.
-- Lancaran: +3 Combat Strength for the whole turn if it starts the turn on an ocean tile.

local CIVILIZATION = "CIVILIZATION_CVS_MALAYSIA"
local QUEST_PREFIX = "BBG_MALAYSIA_QUEST_"
local LANCARAN = "UNIT_CVS_MALAYSIA_UU"
local LANCARAN_ABILITY = "BBG_ABILITY_LANCARAN_OCEAN_START"

local tPlayers = {}
for _, iPlayerID in ipairs(PlayerManager.GetWasEverAliveIDs()) do
	if PlayerConfigurations[iPlayerID]:GetCivilizationTypeName() == CIVILIZATION then
		tPlayers[#tPlayers + 1] = iPlayerID
		tPlayers["ID" .. iPlayerID] = true
	end
end
if #tPlayers == 0 then return end

local tQuests = {}
for tQuest in GameInfo.Quests() do
	tQuests[#tQuests + 1] = tQuest.Index
end

-- Remembers the active quests. Returns true if a remembered quest is no longer active.
local function RefreshQuests(iPlayerID, iMinorID)
	local pPlayer = Players[iPlayerID]
	local pQuests = Game.GetQuestsManager()
	local bEnded = false
	for _, iQuest in ipairs(tQuests) do
		local sKey = QUEST_PREFIX .. iMinorID .. "_" .. iQuest
		local iBefore = pPlayer:GetProperty(sKey) or 0
		local iNow = pQuests:HasActiveQuestFromPlayer(iPlayerID, iMinorID, iQuest) and 1 or 0
		if iBefore ~= iNow then
			pPlayer:SetProperty(sKey, iNow)
			if iNow == 0 then bEnded = true end
		end
	end
	return bEnded
end

-- Quests can end without a reward (war, new era, camp cleared by someone else): refresh as often as possible.
local function RefreshAllQuests()
	for _, iPlayerID in ipairs(tPlayers) do
		if Players[iPlayerID]:IsAlive() then
			for _, iMinorID in ipairs(PlayerManager.GetAliveMinorIDs()) do
				RefreshQuests(iPlayerID, iMinorID)
			end
		end
	end
end

local bGivingEnvoy = false

-- iPreviousSuzerainID is the suzerain before this envoy, -1 if none.
function BBG_Malaysia_OnPlayerGaveInfluenceToken(iMajorID, iMinorID, iAmount, iPreviousSuzerainID)
	if bGivingEnvoy or not tPlayers["ID" .. iMajorID] or iAmount <= 0 then return end
	if not RefreshQuests(iMajorID, iMinorID) then return end
	if iPreviousSuzerainID == nil or iPreviousSuzerainID == -1 or iPreviousSuzerainID == iMajorID then return end
	bGivingEnvoy = true
	Players[iMajorID]:GetInfluence():GiveFreeTokenToPlayer(iMinorID)
	bGivingEnvoy = false
end

-- The ability is only updated here, so it lasts the whole turn wherever the unit moves.
-- All units are checked: a Lancaran upgraded during the turn must lose the ability too.
local function RefreshLancarans()
	local kLancaran = GameInfo.Units[LANCARAN]
	local kOcean = GameInfo.Terrains["TERRAIN_OCEAN"]
	if kLancaran == nil or kOcean == nil or GameInfo.UnitAbilities[LANCARAN_ABILITY] == nil then return end
	for _, iPlayerID in ipairs(tPlayers) do
		local pPlayer = Players[iPlayerID]
		if pPlayer:IsAlive() then
			for _, pUnit in pPlayer:GetUnits():Members() do
				local iWanted = 0
				if pUnit:GetType() == kLancaran.Index then
					local pPlot = Map.GetPlot(pUnit:GetX(), pUnit:GetY())
					if pPlot ~= nil and pPlot:GetTerrainType() == kOcean.Index then iWanted = 1 end
				end
				local pAbilities = pUnit:GetAbility()
				local iCount = pAbilities:GetAbilityCount(LANCARAN_ABILITY)
				if iCount ~= iWanted then
					pAbilities:ChangeAbilityCount(LANCARAN_ABILITY, iWanted - iCount)
				end
			end
		end
	end
end

GameEvents.OnPlayerGaveInfluenceToken.Add(BBG_Malaysia_OnPlayerGaveInfluenceToken)
GameEvents.OnGameTurnStarted.Add(RefreshAllQuests)
GameEvents.OnGameTurnStarted.Add(RefreshLancarans)
GameEvents.PlayerTurnStarted.Add(RefreshAllQuests)
GameEvents.PlayerTurnStartComplete.Add(RefreshAllQuests)
