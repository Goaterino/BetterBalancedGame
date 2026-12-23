-- Districts listed here can only be placed next to their own city center (UI filter).
if BBG_AdjacentDistricts == nil then
	BBG_AdjacentDistricts = {}
	for _, sType in ipairs({"DISTRICT_SUK_TORFBAEIR"}) do
		local kDistrict = GameInfo.Districts[sType]
		if kDistrict ~= nil then
			BBG_AdjacentDistricts[kDistrict.Hash] = true
		end
	end

	if next(BBG_AdjacentDistricts) ~= nil then
		local Base = CityManager

		local function IsNextToCenter(pCity, x, y)
			return Map.GetPlotDistance(x, y, pCity:GetX(), pCity:GetY()) == 1
		end

		local function FilterPlots(pCity, tResults, ePlots)
			if tResults ~= nil and tResults[ePlots] ~= nil then
				local tKept = {}
				for _, iPlot in ipairs(tResults[ePlots]) do
					local pPlot = Map.GetPlotByIndex(iPlot)
					if pPlot ~= nil and IsNextToCenter(pCity, pPlot:GetX(), pPlot:GetY()) then
						table.insert(tKept, iPlot)
					end
				end
				tResults[ePlots] = tKept
			end
			return tResults
		end

		-- True if the parameters place a restricted district on a tile that is not next to the center
		local function IsRefused(pCity, tParameters, eDistrict, eX, eY)
			if type(tParameters) ~= "table" or not BBG_AdjacentDistricts[tParameters[eDistrict] or 0] then
				return false
			end
			local x, y = tParameters[eX], tParameters[eY]
			return x ~= nil and y ~= nil and not IsNextToCenter(pCity, x, y)
		end

		local Wrap = {}

		function Wrap.GetOperationTargets(pCity, eOperation, tParameters, ...)
			local tResults = Base.GetOperationTargets(pCity, eOperation, tParameters, ...)
			if eOperation == CityOperationTypes.BUILD and type(tParameters) == "table"
				and BBG_AdjacentDistricts[tParameters[CityOperationTypes.PARAM_DISTRICT_TYPE] or 0] then
				return FilterPlots(pCity, tResults, CityOperationResults.PLOTS)
			end
			return tResults
		end

		-- Tiles to purchase shown while the district is being placed
		function Wrap.GetCommandTargets(pCity, eCommand, ...)
			local tResults = Base.GetCommandTargets(pCity, eCommand, ...)
			if eCommand == CityCommandTypes.PURCHASE and UI.GetInterfaceMode() == InterfaceModeTypes.DISTRICT_PLACEMENT
				and BBG_AdjacentDistricts[UI.GetInterfaceModeParameter(CityOperationTypes.PARAM_DISTRICT_TYPE) or 0] then
				return FilterPlots(pCity, tResults, CityCommandResults.PLOTS)
			end
			return tResults
		end

		function Wrap.CanStartOperation(pCity, eOperation, ...)
			if eOperation == CityOperationTypes.BUILD then
				for i = 1, select("#", ...) do
					if IsRefused(pCity, (select(i, ...)), CityOperationTypes.PARAM_DISTRICT_TYPE, CityOperationTypes.PARAM_X, CityOperationTypes.PARAM_Y) then
						return false
					end
				end
			end
			return Base.CanStartOperation(pCity, eOperation, ...)
		end

		-- District bought with gold or faith (same parameter keys as StrategicView_MapPlacement.lua)
		function Wrap.CanStartCommand(pCity, eCommand, ...)
			if eCommand == CityCommandTypes.PURCHASE then
				for i = 1, select("#", ...) do
					if IsRefused(pCity, (select(i, ...)), CityOperationTypes.PARAM_DISTRICT_TYPE, CityOperationTypes.PARAM_X, CityOperationTypes.PARAM_Y) then
						return false
					end
				end
			end
			return Base.CanStartCommand(pCity, eCommand, ...)
		end

		-- Only this UI context sees the wrapper: the shared CityManager table is not modified
		CityManager = setmetatable(Wrap, { __index = Base })

		-- ProductionPanel / DistrictPlotIconManager: tiles to purchase are listed outside the placement mode
		local BaseAlternative = GetCityRelatedPlotIndexesDistrictsAlternative
		function GetCityRelatedPlotIndexesDistrictsAlternative(pCity, eDistrictHash)
			local tPlots = BaseAlternative(pCity, eDistrictHash)
			if BBG_AdjacentDistricts[eDistrictHash] then
				return FilterPlots(pCity, { PLOTS = tPlots }, "PLOTS").PLOTS
			end
			return tPlots
		end
	end
end
