-- Armenia: first Great Person of each type, actions given back on upgrade, no more Great General points on Ayrudzi promotions.
-- See sql/BBG_Expanded/Armenia.sql

local CIVILIZATION = "CIVILIZATION_CVS_ARMENIA"
local LEADER = "LEADER_CVS_TIGRANES_II"
local AMENITY_PREFIX = "BBG_ARMENIA_AMENITY_"
local GENERAL_DEBT = "BBG_ARMENIA_GENERAL_DEBT"

local tArmenia, tTigranes = {}, {}
for _, iPlayerID in ipairs(PlayerManager.GetWasEverAliveIDs()) do
	if PlayerConfigurations[iPlayerID]:GetCivilizationTypeName() == CIVILIZATION then
		tArmenia[iPlayerID] = true
	end
	if PlayerConfigurations[iPlayerID]:GetLeaderTypeName() == LEADER then
		tTigranes[iPlayerID] = true
	end
end
if next(tArmenia) == nil and next(tTigranes) == nil then return end

-- Great Person unit -> amenity modifier. Eligible classes are the ones with a modifier in the SQL file.
local tAmenityModifiers = {}
for tRow in GameInfo.Modifiers() do
	if string.sub(tRow.ModifierId, 1, #AMENITY_PREFIX) == AMENITY_PREFIX then
		local tClass = GameInfo.GreatPersonClasses[string.sub(tRow.ModifierId, #AMENITY_PREFIX + 1)]
		local tUnit = tClass ~= nil and GameInfo.Units[tClass.UnitType] or nil
		if tUnit ~= nil then
			tAmenityModifiers[tUnit.Index] = tRow.ModifierId
		end
	end
end

-- The first Great Person of each type gives +1 Amenity to every matching district, present and future. Once per type.
function BBG_Armenia_OnUnitCreated(iPlayerID, iUnitID)
	if not tArmenia[iPlayerID] then return end
	local pPlayer = Players[iPlayerID]
	local pUnit = UnitManager.GetUnit(iPlayerID, iUnitID)
	if pUnit == nil then return end
	local sModifier = tAmenityModifiers[pUnit:GetType()]
	if sModifier == nil or pPlayer:GetProperty(sModifier) == 1 then return end
	pPlayer:SetProperty(sModifier, 1)
	pPlayer:AttachModifierByID(sModifier)
end

-- Tigranes: an upgraded unit gets its movement and attacks back.
-- UnitCreated is too early, the engine removes the moves of the new unit after it.
function BBG_Tigranes_OnUnitUpgraded(iPlayerID, iUnitID)
	if not tTigranes[iPlayerID] then return end
	local pUnit = UnitManager.GetUnit(iPlayerID, iUnitID)
	if pUnit == nil then return end
	UnitManager.RestoreMovement(pUnit)
	UnitManager.RestoreUnitAttacks(pUnit)
end

-- BBG Expanded gives ceil(Combat / 4) Great General points on each Ayrudzi promotion (CVS_Armenia_UU_Promotion in Armenia_Scripts.lua),
-- they are taken back here. REMOVE this part if that function is removed from BBG Expanded, it would become a penalty.
local tAyrudzi = GameInfo.Units["UNIT_CVS_ARMENIA_UU"]
local tGeneral = GameInfo.GreatPersonClasses["GREAT_PERSON_CLASS_GENERAL"]
local iPromotionPoints = tAyrudzi ~= nil and math.ceil(tAyrudzi.Combat / 4) or 0

function BBG_Armenia_OnUnitPromoted(iPlayerID, iUnitID)
	if tAyrudzi == nil or tGeneral == nil or not tArmenia[iPlayerID] then return end
	local pPlayer = Players[iPlayerID]
	local pUnit = UnitManager.GetUnit(iPlayerID, iUnitID)
	if pUnit == nil or pUnit:GetType() ~= tAyrudzi.Index then return end
	local pPoints = pPlayer:GetGreatPeoplePoints()
	if pPoints:GetPointsTotal(tGeneral.Index) >= iPromotionPoints then
		pPoints:ChangePointsTotal(tGeneral.Index, -iPromotionPoints)
	else
		-- The total can't be negative: the points are not given yet, take them back at the next turn.
		pPlayer:SetProperty(GENERAL_DEBT, (pPlayer:GetProperty(GENERAL_DEBT) or 0) + iPromotionPoints)
	end
end

function BBG_Armenia_OnPlayerTurnStarted(iPlayerID)
	if not tArmenia[iPlayerID] or tGeneral == nil then return end
	local pPlayer = Players[iPlayerID]
	local iDebt = pPlayer:GetProperty(GENERAL_DEBT) or 0
	if iDebt > 0 then
		pPlayer:SetProperty(GENERAL_DEBT, 0)
		pPlayer:GetGreatPeoplePoints():ChangePointsTotal(tGeneral.Index, -iDebt)
	end
end

GameEvents.UnitCreated.Add(BBG_Armenia_OnUnitCreated)
GameEvents.PlayerTurnStarted.Add(BBG_Armenia_OnPlayerTurnStarted)
Events.UnitUpgraded.Add(BBG_Tigranes_OnUnitUpgraded)
Events.UnitPromoted.Add(BBG_Armenia_OnUnitPromoted)
