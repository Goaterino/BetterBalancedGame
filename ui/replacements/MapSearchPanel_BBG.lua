-- ===========================================================================
-- Map search: tells original woods from replanted ones. Replanted woods give no yield when removed.
-- Also starts the search when a suggestion is clicked.
-- Loaded by the wildcard include("MapSearchPanel_", true) at the end of MapSearchPanel.lua.
--
-- Installed when the panel is first opened, not at load time: Better Spectator Mod ships a full copy
-- of the panel under a name matched by the same wildcard, which would erase a wrapper set before it.
-- ===========================================================================

-- Word: hidden search word standing for the whole name. The game splits the boxes on spaces and the
-- filter box excludes a plot matching ANY word: "Replanted Woods" would otherwise exclude all woods.
local ORIGINAL  = { Name = "LOC_BBG_MAP_SEARCH_WOODS_ORIGINAL",  Word = "bbgwoodsoriginal" };
local REPLANTED = { Name = "LOC_BBG_MAP_SEARCH_WOODS_REPLANTED", Word = "bbgwoodsreplanted" };

local function AddSuggestion(tTerm)
	local sName = Locale.Lookup(tTerm.Name);
	local sWoods = Locale.Lookup("LOC_FEATURE_FOREST_NAME");
	-- The first field is the text written in the box, the second one is what is searched:
	-- typing "woods" must also suggest both names in languages where they do not contain that word.
	local sSearched = sName;
	if not string.find(Locale.ToLower(sName), Locale.ToLower(sWoods), 1, true) then
		sSearched = sName .. " " .. sWoods;
	end
	Search.AddData(SEARCHCONTEXT_SUGGESTIONS, sName, sSearched, "");
end

-- Replaces each full name found in the text by its hidden word, then lets the game split the rest.
local function SplitTerms(BaseLocale, sText)
	local sRest = " " .. BaseLocale.ToLower(sText) .. " ";
	local tWords = {};
	for _, tTerm in ipairs({ ORIGINAL, REPLANTED }) do
		local sName = " " .. BaseLocale.ToLower(BaseLocale.Lookup(tTerm.Name)) .. " ";
		local iStart, iEnd = string.find(sRest, sName, 1, true);
		if iStart ~= nil then
			table.insert(tWords, tTerm.Word);
			sRest = string.sub(sRest, 1, iStart) .. string.sub(sRest, iEnd);
		end
	end
	if #tWords == 0 then
		return BaseLocale.SplitString(sText);
	end
	if string.find(sRest, "%S") then
		for _, sWord in ipairs(BaseLocale.SplitString(sRest)) do
			if string.find(sWord, "%S") then
				table.insert(tWords, sWord);
			end
		end
	end
	return tWords;
end

-- The event can fire several times. The handler is not removed here: that could make the event skip the next one.
local bInstalled = false;

local function Install()
	if bInstalled then
		return;
	end
	bInstalled = true;

	local BaseGetPlotSearchTerms = GetPlotSearchTerms;
	GetPlotSearchTerms = function(data)
		local tTerms = BaseGetPlotSearchTerms(data);
		if data.FeatureType == "FEATURE_FOREST" then
			local tTerm = data.FeatureAdded and REPLANTED or ORIGINAL;
			table.insert(tTerms, Locale.Lookup(tTerm.Name));
			table.insert(tTerms, tTerm.Word);
		end
		return tTerms;
	end

	-- Only this panel sees the replaced SplitString
	local BaseLocale = Locale;
	Locale = setmetatable({
		SplitString = function(sText) return SplitTerms(BaseLocale, sText); end
	}, { __index = BaseLocale });

	-- The game only fills the box. Nothing to start while the search box is empty (suggestion clicked in the filter box).
	local BaseOnSuggestionClicked = OnSuggestionClicked;
	OnSuggestionClicked = function(pEditBox, sSuggestion)
		BaseOnSuggestionClicked(pEditBox, sSuggestion);
		local sSearch = Controls.MapSearchBox:GetText();
		if sSearch ~= nil and sSearch ~= "" then
			OnSearchCommit();
		end
	end

	if g_bSuggestionsInitialized then
		AddSuggestion(ORIGINAL);
		AddSuggestion(REPLANTED);
		Search.Optimize(SEARCHCONTEXT_SUGGESTIONS);
	end
end

LuaEvents.MapSearch_PanelOpened.Add(Install);
