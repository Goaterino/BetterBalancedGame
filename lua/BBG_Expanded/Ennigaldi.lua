-- Ennigaldi: buildings of a type already present in the empire cost 20% less Production.
-- The discount is a credit of 20% of the cost, written once per building and per city.

local LEADER = "LEADER_MER_ENNIGALDI"
local GRANT_PREFIX = "BBG_ENNIGALDI_GRANT_"
local UNLOCK_PREFIX = "BBG_ENNIGALDI_UNLOCK_"
local CREDIT_PREFIX = "BBG_ENNIGALDI_CREDIT_"

local tPlayers = {}
for _, iPlayerID in ipairs(PlayerManager.GetWasEverAliveIDs()) do
	if PlayerConfigurations[iPlayerID]:GetLeaderTypeName() == LEADER then
		tPlayers[iPlayerID] = true
	end
end
if next(tPlayers) == nil then return end

-- Eligible buildings are the ones with a grant modifier, see sql/BBG_Expanded/Ennigaldi.sql
local tEligible = {}
for tRow in GameInfo.Modifiers() do
	if string.sub(tRow.ModifierId, 1, #GRANT_PREFIX) == GRANT_PREFIX then
		local tBuilding = GameInfo.Buildings[string.sub(tRow.ModifierId, #GRANT_PREFIX + 1)]
		if tBuilding ~= nil then
			tEligible[tBuilding.Index] = tBuilding
		end
	end
end

-- Mutually exclusive buildings, in both directions
local tExclusives = {}
local function AddExclusive(sBuilding, sOther)
	local tBuilding, tOther = GameInfo.Buildings[sBuilding], GameInfo.Buildings[sOther]
	if tBuilding ~= nil and tOther ~= nil then
		tExclusives[tBuilding.Index] = tExclusives[tBuilding.Index] or {}
		tExclusives[tBuilding.Index][tOther.Index] = true
	end
end
for tRow in GameInfo.MutuallyExclusiveBuildings() do
	AddExclusive(tRow.Building, tRow.MutuallyExclusiveBuilding)
	AddExclusive(tRow.MutuallyExclusiveBuilding, tRow.Building)
end

local function IsNaturalInteger(n)
	return type(n) == "number" and n >= 0 and n < 2^31 and n == math.floor(n)
end

local function UnlockExistingBuildings(pPlayer)
	for _, pCity in pPlayer:GetCities():Members() do
		local pBuildings = pCity:GetBuildings()
		for iBuilding, tBuilding in pairs(tEligible) do
			local sUnlock = UNLOCK_PREFIX .. tBuilding.BuildingType
			if pBuildings:HasBuilding(iBuilding) and pPlayer:GetProperty(sUnlock) ~= 1 then
				pPlayer:SetProperty(sUnlock, 1)
			end
		end
	end
end

-- Plot of the completed district hosting the building, nil if there is none.
local function GetBuildingPlotIndex(pCity, tBuilding)
	local sDistrict = tBuilding.PrereqDistrict
	if sDistrict == nil or sDistrict == "DISTRICT_CITY_CENTER" then
		return Map.GetPlot(pCity:GetX(), pCity:GetY()):GetIndex()
	end
	local tTypes = {sDistrict}
	for tReplace in GameInfo.DistrictReplaces() do
		if tReplace.ReplacesDistrictType == sDistrict then
			table.insert(tTypes, tReplace.CivUniqueDistrictType)
		end
	end
	local pDistricts = pCity:GetDistricts()
	for _, sType in ipairs(tTypes) do
		local tDistrict = GameInfo.Districts[sType]
		if tDistrict ~= nil and pDistricts:HasDistrict(tDistrict.Index) then
			local pDistrict = pDistricts:GetDistrict(tDistrict.Index)
			if pDistrict ~= nil and pDistrict:IsComplete() then
				return Map.GetPlot(pDistrict:GetX(), pDistrict:GetY()):GetIndex()
			end
		end
	end
	return nil
end

-- Only the head of the queue is credited: crediting another building removes a mutually exclusive one from the queue.
local function CanCredit(pPlayer, pCity, tBuilding)
	return pCity:GetBuildQueue():CurrentlyBuilding() == tBuilding.BuildingType
		and pPlayer:GetProperty(UNLOCK_PREFIX .. tBuilding.BuildingType) == 1
		and not pCity:GetBuildings():HasBuilding(tBuilding.Index) -- pillaged buildings are repairs
end

local function HasExclusiveInProgress(pCity, iBuilding)
	for iOther in pairs(tExclusives[iBuilding] or {}) do
		if pCity:GetBuildQueue():HasBuildingProductionProgress(0, iOther) then return true end
	end
	return false
end

-- Credit of a building without any progress. The production overflow is not touched.
local function CreditNewBuilding(pCity, tBuilding)
	local iPlot = GetBuildingPlotIndex(pCity, tBuilding)
	if iPlot == nil then return end
	pCity:SetProperty(CREDIT_PREFIX .. tBuilding.BuildingType, 1)
	pCity:GetBuildQueue():CreateIncompleteBuilding(tBuilding.Index, iPlot, 20)
end

function BBG_Ennigaldi_OnBuildingConstructed(iPlayerID, iCityID, iBuilding)
	if not tPlayers[iPlayerID] then return end
	local tBuilding = tEligible[iBuilding]
	if tBuilding == nil then return end
	local pPlayer = Players[iPlayerID]
	pPlayer:SetProperty(UNLOCK_PREFIX .. tBuilding.BuildingType, 1)
	local pCity = pPlayer:GetCities():FindID(iCityID)
	if pCity ~= nil then
		pCity:SetProperty(CREDIT_PREFIX .. tBuilding.BuildingType, nil)
	end
end

-- Runs before the cities produce: buildings without any progress get their credit here, for the AI too.
function BBG_Ennigaldi_OnPlayerTurnStarted(iPlayerID)
	if not tPlayers[iPlayerID] then return end
	local pPlayer = Players[iPlayerID]
	UnlockExistingBuildings(pPlayer)
	for _, pCity in pPlayer:GetCities():Members() do
		local pBuildQueue = pCity:GetBuildQueue()
		local sBuilding = pBuildQueue:CurrentlyBuilding()
		local tBuilding = sBuilding ~= nil and GameInfo.Buildings[sBuilding] or nil
		-- The credit property is not checked: no progress means that a previous credit was lost.
		if tBuilding ~= nil and tEligible[tBuilding.Index] ~= nil and CanCredit(pPlayer, pCity, tBuilding)
			and not pBuildQueue:HasBuildingProductionProgress(0, tBuilding.Index) then
			CreditNewBuilding(pCity, tBuilding)
		end
	end
end

-- Sent by Ennigaldi_UI.lua, progress and cost are only readable in the UI. Everything else is checked again here.
function BBG_Ennigaldi_OnCredit(iPlayerID, kParameters)
	if not tPlayers[iPlayerID] or type(kParameters) ~= "table" then return end
	local iCityID, iBuilding = kParameters.iCityID, kParameters.iBuilding
	local nProgress, nCost = kParameters.nProgress, kParameters.nCost
	if type(iCityID) ~= "number" or type(iBuilding) ~= "number" then return end
	if not IsNaturalInteger(nProgress) or not IsNaturalInteger(nCost) or nCost == 0 or nProgress > nCost then return end

	local tBuilding = tEligible[iBuilding]
	local pPlayer = Players[iPlayerID]
	local pCity = pPlayer:GetCities():FindID(iCityID)
	if tBuilding == nil or pCity == nil or not CanCredit(pPlayer, pCity, tBuilding) then return end
	local pBuildQueue = pCity:GetBuildQueue()
	local sCredit = CREDIT_PREFIX .. tBuilding.BuildingType
	if pCity:GetProperty(sCredit) == 1 then return end
	-- The UI value is outdated if it disagrees with the gameplay
	local bHasProgress = pBuildQueue:HasBuildingProductionProgress(0, iBuilding) and true or false
	if (nProgress > 0) ~= bHasProgress then return end

	if nProgress == 0 then
		-- Building just selected. The credit would erase the progress of an exclusive building: wait for the next turn,
		-- the player may only be trying out choices.
		if not HasExclusiveInProgress(pCity, iBuilding) then
			CreditNewBuilding(pCity, tBuilding)
		end
		return
	end
	local iPlot = GetBuildingPlotIndex(pCity, tBuilding)
	if iPlot == nil then return end

	-- Set before acting: completing the building fires BuildingConstructed at once, which clears it.
	pCity:SetProperty(sCredit, 1)
	if 5 * nProgress >= 4 * nCost then
		-- The remaining progress goes to the city's overflow when the building is granted, so write the surplus first, even 0.
		-- Rounded down on purpose, balance choice.
		pBuildQueue:CreateIncompleteBuilding(iBuilding, iPlot, math.floor((100 * nProgress - 80 * nCost) / nCost))
		pCity:AttachModifierByID(GRANT_PREFIX .. tBuilding.BuildingType)
		if pCity:GetProperty(sCredit) == 1 then
			-- Not cleared by BuildingConstructed, the grant was refused: give the progress back, the building completes next turn.
			pBuildQueue:CreateIncompleteBuilding(iBuilding, iPlot, 99)
		end
	else
		pBuildQueue:CreateIncompleteBuilding(iBuilding, iPlot, math.min(99, math.floor((100 * nProgress + nCost - 1) / nCost) + 20))
	end
end

GameEvents.BuildingConstructed.Add(BBG_Ennigaldi_OnBuildingConstructed)
GameEvents.PlayerTurnStarted.Add(BBG_Ennigaldi_OnPlayerTurnStarted)
GameEvents.BBG_Ennigaldi_Credit.Add(BBG_Ennigaldi_OnCredit)

-- Buildings already there when the game is loaded. Last, so that an error here does not prevent the registrations.
for iPlayerID in pairs(tPlayers) do
	UnlockExistingBuildings(Players[iPlayerID])
end
