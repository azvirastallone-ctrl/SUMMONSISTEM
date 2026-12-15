--========================================================
-- STELLAR ODYSSEY - GLOBAL BANNER ROTATIONS
-- ServerScriptService > StellarServer > GlobalBannerRotations
-- Shared DataStore selection across ALL live game servers.
-- Stellar I / II: no consecutive repeats and never same at once.
-- Eternal: independent random selection from CommonFiveStar.
--========================================================

local DataStoreService = game:GetService("DataStoreService")

local GlobalBannerRotations = {}

local STORE = DataStoreService:GetDataStore("StellarOdyssey_GlobalRotations_V1")
local STORE_KEY = "CurrentFeaturedItems"
local CACHE_SECONDS = 12

local cachedSelections = nil
local cachedAt = 0

local function CopyArray(source)
	local result = {}
	if type(source) == "table" then
		for _, value in ipairs(source) do
			table.insert(result, value)
		end
	end
	return result
end

local function PickRandom(pool, excludedA, excludedB)
	local candidates = {}
	for _, item in ipairs(pool) do
		if item ~= excludedA and item ~= excludedB then
			table.insert(candidates, item)
		end
	end

	-- If exclusions leave no candidates, relax the second exclusion first.
	if #candidates == 0 then
		for _, item in ipairs(pool) do
			if item ~= excludedA then
				table.insert(candidates, item)
			end
		end
	end

	-- A one-character pool cannot satisfy a no-repeat rule.
	if #candidates == 0 then
		return pool[1]
	end

	return candidates[math.random(1, #candidates)]
end

local function GetPeriod(duration, now)
	duration = math.max(1, tonumber(duration) or 1)
	return math.floor(now / duration)
end

local function BuildFallback(config, now)
	local result = {}
	for _, key in ipairs({ "Stellar", "Stellar2", "Eternal" }) do
		local banner = config.Banners[key]
		local pool = banner and CopyArray(banner.FeaturedRotation) or {}
		if #pool > 0 then
			local period = GetPeriod(banner.RotationSeconds, now)
			local index = (period % #pool) + 1
			result[key] = pool[index]
		end
	end
	return result
end

function GlobalBannerRotations.GetSelections(config)
	local now = os.time()

	if cachedSelections and now - cachedAt < CACHE_SECONDS then
		return cachedSelections
	end

	local stellarPool = CopyArray(config.Banners.Stellar.FeaturedRotation)
	local stellar2Pool = CopyArray(config.Banners.Stellar2.FeaturedRotation)
	local eternalPool = CopyArray(config.Banners.Eternal.FeaturedRotation)

	local stellarPeriod = GetPeriod(config.Banners.Stellar.RotationSeconds, now)
	local stellar2Period = GetPeriod(config.Banners.Stellar2.RotationSeconds, now)
	local eternalPeriod = GetPeriod(config.Banners.Eternal.RotationSeconds, now)

	local success, stored = pcall(function()
		return STORE:UpdateAsync(STORE_KEY, function(previous)
			local state = type(previous) == "table" and previous or {}
			state.Version = 1
			state.Stellar = type(state.Stellar) == "table" and state.Stellar or {}
			state.Stellar2 = type(state.Stellar2) == "table" and state.Stellar2 or {}
			state.Eternal = type(state.Eternal) == "table" and state.Eternal or {}

			local oldStellar = state.Stellar.Current
			local oldStellar2 = state.Stellar2.Current

			-- The two Stellar banners rotate together on their configured 12h clock.
			-- Each avoids its own previous featured character; Stellar II also
			-- avoids the newly selected Stellar I character.
			if state.Stellar.Period ~= stellarPeriod
				or state.Stellar2.Period ~= stellar2Period then

				local newStellar = PickRandom(stellarPool, oldStellar, nil)
				local newStellar2 = PickRandom(stellar2Pool, oldStellar2, newStellar)

				state.Stellar.Previous = oldStellar
				state.Stellar.Current = newStellar
				state.Stellar.Period = stellarPeriod

				state.Stellar2.Previous = oldStellar2
				state.Stellar2.Current = newStellar2
				state.Stellar2.Period = stellar2Period
			end

			-- Eternal uses the same CommonFiveStar pool, but is independent of
			-- both Stellar banners and may feature the same character.
			if state.Eternal.Period ~= eternalPeriod then
				state.Eternal.Previous = state.Eternal.Current
				state.Eternal.Current = PickRandom(eternalPool, nil, nil)
				state.Eternal.Period = eternalPeriod
			end

			return state
		end)
	end)

	local selections
	if success and type(stored) == "table" then
		selections = {
			Stellar = stored.Stellar and stored.Stellar.Current,
			Stellar2 = stored.Stellar2 and stored.Stellar2.Current,
			Eternal = stored.Eternal and stored.Eternal.Current,
		}
	else
		warn("[Stellar Odyssey] Global rotation DataStore failed; using time-based fallback:", stored)
		selections = BuildFallback(config, now)
	end

	-- Validate the stored selections against the current catalog pools.
	local function IsInPool(value, pool)
		for _, item in ipairs(pool) do
			if item == value then return true end
		end
		return false
	end

	if not IsInPool(selections.Stellar, stellarPool)
		or not IsInPool(selections.Stellar2, stellar2Pool)
		or selections.Stellar == selections.Stellar2 then
		-- Repair invalid/migrated records atomically on the next request.
		local repairedStellar = PickRandom(stellarPool, nil, nil)
		local repairedStellar2 = PickRandom(stellar2Pool, nil, repairedStellar)
		selections.Stellar = repairedStellar
		selections.Stellar2 = repairedStellar2
	end

	if not IsInPool(selections.Eternal, eternalPool) then
		selections.Eternal = PickRandom(eternalPool, nil, nil)
	end

	cachedSelections = selections
	cachedAt = now
	return selections
end

function GlobalBannerRotations.GetFeatured(config, bannerKey)
	if bannerKey == "Stellar" or bannerKey == "Stellar2" or bannerKey == "Eternal" then
		local selections = GlobalBannerRotations.GetSelections(config)
		return selections[bannerKey]
	end

	-- Other banners retain the existing epoch-aligned global rotation.
	local banner = config.Banners[bannerKey]
	if not banner or type(banner.FeaturedRotation) ~= "table" or #banner.FeaturedRotation == 0 then
		return nil
	end

	local duration = math.max(1, tonumber(banner.RotationSeconds) or 1)
	local period = math.floor(os.time() / duration)
	return banner.FeaturedRotation[(period % #banner.FeaturedRotation) + 1]
end

return GlobalBannerRotations
