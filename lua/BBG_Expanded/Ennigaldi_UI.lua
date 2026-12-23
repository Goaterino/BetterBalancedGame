-- Ennigaldi: asks Ennigaldi.lua to credit the buildings selected or in progress, their progress is only readable in the UI.

local LEADER = "LEADER_MER_ENNIGALDI"
local UNLOCK_PREFIX = "BBG_ENNIGALDI_UNLOCK_"
local CREDIT_PREFIX = "BBG_ENNIGALDI_CREDIT_"
local MAX_READS = 3

local m_iReadyTurn = -1	-- turn whose production is done for the local player
local m_nReads = 0		-- reads left after the last trigger
local m_tSent = {}		-- credits already requested this turn
local m_tRefreshed = {}	-- progress bars already refreshed this turn

-- Tenths, rounded: the request only carries integers.
local function ToTenths(n)
	return math.floor(n * 10 + 0.5)
end

local function OnTrigger()
	m_nReads = MAX_READS
end

-- GetBuildingProgress stays outdated after a credit. Building again the head of the queue updates it.
-- Never without PARAM_INSERT_MODE: the rest of the queue could be lost.
local function RefreshProgress(pCity, tBuilding)
	local tParameters = {}
	tParameters[CityOperationTypes.PARAM_BUILDING_TYPE] = tBuilding.Hash
	tParameters[CityOperationTypes.PARAM_INSERT_MODE] = CityOperationTypes.VALUE_REPLACE_AT
	tParameters[CityOperationTypes.PARAM_QUEUE_DESTINATION_LOCATION] = 0
	CityManager.RequestOperation(pCity, CityOperationTypes.BUILD, tParameters)
end

local function Scan()
	local iPlayerID = Game.GetLocalPlayer()
	if iPlayerID == nil or iPlayerID < 0 or PlayerConfigurations[iPlayerID]:GetLeaderTypeName() ~= LEADER then return end
	-- The credit overwrites the progress: a value read before the city produces would cancel its production.
	local pPlayer = Players[iPlayerID]
	if m_iReadyTurn ~= Game.GetCurrentGameTurn() or not pPlayer:IsTurnActive() then return end

	for _, pCity in pPlayer:GetCities():Members() do
		local pBuildQueue = pCity:GetBuildQueue()
		local iHash = pBuildQueue:GetCurrentProductionTypeHash()
		-- 0 is an empty queue, but also the index of a building
		local tBuilding = iHash ~= nil and iHash ~= 0 and GameInfo.Buildings[iHash] or nil
		if tBuilding ~= nil and pPlayer:GetProperty(UNLOCK_PREFIX .. tBuilding.BuildingType) == 1
			and not pCity:GetBuildings():HasBuilding(tBuilding.Index) then
			local sKey = iPlayerID .. "_" .. pCity:GetID() .. "_" .. tBuilding.Index
			if pCity:GetProperty(CREDIT_PREFIX .. tBuilding.BuildingType) == 1 then
				-- Marked before the request, which fires CityProductionChanged again.
				if m_tSent[sKey] and not m_tRefreshed[sKey] then
					m_tRefreshed[sKey] = true
					RefreshProgress(pCity, tBuilding)
				end
			elseif not m_tSent[sKey] then
				m_tSent[sKey] = true
				local kParameters = {}
				kParameters.OnStart = "BBG_Ennigaldi_Credit"
				kParameters.iCityID = pCity:GetID()
				kParameters.iBuilding = tBuilding.Index
				kParameters.nProgress = ToTenths(pBuildQueue:GetBuildingProgress(tBuilding.Index))
				kParameters.nCost = ToTenths(pBuildQueue:GetBuildingCost(tBuilding.Index))
				UI.RequestPlayerOperation(iPlayerID, PlayerOperations.EXECUTE_SCRIPT, kParameters)
				OnTrigger() -- keep reading until the credit is visible
			end
		end
	end
end

-- Properties may not be readable yet when the event arrives: read again on the next batches, then stop.
-- SetUpdate is not an option, the game loads this context hidden.
local function OnPublishComplete()
	if m_nReads > 0 then
		m_nReads = m_nReads - 1
		Scan()
	end
end

local function OnTurnReady()
	local iTurn = Game.GetCurrentGameTurn()
	if m_iReadyTurn ~= iTurn then
		m_iReadyTurn = iTurn
		m_tSent = {}
		m_tRefreshed = {}
	end
	OnTrigger()
	Scan()
end

Events.LocalPlayerTurnBegin.Add(OnTurnReady)
Events.LoadGameViewStateDone.Add(OnTurnReady)
Events.CityProductionChanged.Add(OnTrigger)
Events.CityProductionUpdated.Add(OnTrigger)
Events.CityProductionCompleted.Add(OnTrigger)
Events.CityMadePurchase.Add(OnTrigger)
Events.BuildingAddedToMap.Add(OnTrigger)
Events.CityAddedToMap.Add(OnTrigger)
Events.GameCoreEventPublishComplete.Add(OnPublishComplete)
-- The credit is done: it can take longer than MAX_READS batches in multiplayer.
Events.PlayerOperationComplete.Add(OnTrigger)
if Events.CityPropertyChanged ~= nil then -- not used by the game's own scripts
	Events.CityPropertyChanged.Add(OnTrigger)
end
