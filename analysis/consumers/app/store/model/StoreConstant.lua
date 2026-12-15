local storeType = {}
storeType.none 						= 0 --无类型
storeType.blackStore 				= 1 --黑市商店
storeType.imperialDisposableStore 	= 2 --皇城一次性商店
storeType.imperialStore 			= 3 --皇城商店
storeType.nationDisposableStore 	= 4 --国家一次性商店
storeType.nationStore 				= 5 --国家商店
storeType.awakeningStore 			= 6 --觉醒商店
storeType.chamberDisposableStore 	= 7 --议事厅一次性商店
storeType.chamberStore 				= 8 --议事厅商店
storeType.landMineWarDisposableStore= 9	--田矿战一次性商店
storeType.landMineWarStore 			= 10--田矿战商店
storeType.warCraftStore				= 11--争霸商店
storeType.mysteryStore				= 12--将魂商店(神秘商店)
storeType.tokenStore				= 13--军令商店 
storeType.gossipStore				= 14--武将觉醒商店
storeType.chariotStore				= 15--战车商店
storeType.GloryStore				= 16--荣誉商店
storeType.CrossServiceArena			= 18--跨服擂台商店
storeType.CrossServiceNationTask	= 19--跨服国战商店
storeType.CrossServiceNationTaskET	= 20--神魂商店
storeType.HeroStarStore				= 21--将星商店
storeType.ArenaCelebrateStore		= 22--庆功商店
storeType.GoldSoul					= 23--金魂商店
storeType.GreenSuits				= 24--绿色命格商店
storeType.BuleSuits					= 25--蓝色命格商店
storeType.PurpleSuits				= 26--紫色命格商店
storeType.OrangeSuits				= 27--橙色命格商店
storeType.RedSuits					= 28--红色命格商店
storeType.Corps						= 29--军团商店

local storeLimitItem 				= {}



local constantMgr = {}

function constantMgr.PackageTheTable( table )
	
	local mt = {
		__newindex = function ( t,k,v )
			assert(not t,"You are changing a read-only element!!")
		end
	}

	setmetatable(table,mt)
end

function constantMgr.GetAllStoreType(  )
	
	local mt = getmetatable(storeType)

	if not mt then
		constantMgr.PackageTheTable(storeType)
	end

	return storeType
end

function constantMgr.GetTypes( type )
	local single = {storeType.blackStore,storeType.awakeningStore,storeType.mysteryStore,storeType.warCraftStore,storeType.imperialDisposableStore,storeType.gossipStore,storeType.landMineWarDisposableStore,storeType.GloryStore,storeType.ArenaCelebrateStore,storeType.Corps}
	local types = {type}
	
	for i=1,#single do
		if type == single[i] then
			if type == storeType.GloryStore and PlayerData.startServerDay >= 20 then
				types[2] = storeType.CrossServiceNationTaskET
			end
			if type == storeType.GloryStore and PlayerData.startServerDay >= 20 and VersionMgr.IsEnable(VersionMgr.FuncEnum.JJXT) then
				types[3] = storeType.GoldSoul
			end 
			return constantMgr.CheckType(types)
		end
	end

	if type == storeType.CrossServiceArena then
		types[2] = storeType.CrossServiceNationTask
		types[3] = storeType.ArenaCelebrateStore
		return constantMgr.CheckType(types)
	end

	-- if type == storeType.landMineWarStore then
	-- 	types[2] = storeType.chariotStore
	-- 	return types
	-- end

	types[2] = type - 1
	if type == storeType.GreenSuits then
		types = {storeType.GreenSuits,storeType.BuleSuits,storeType.PurpleSuits,storeType.OrangeSuits,storeType.RedSuits}
	end
	return  constantMgr.CheckType(types)
end

function constantMgr.CheckType( types )
	return types
end

function constantMgr.CheckLimitItemInit(  )
	if storeLimitItem.init then
		return
	end

	storeLimitItem = {}

	--gold
	if not VersionMgr.IsEnable(VersionMgr.FuncEnum.JJXT) then
		storeLimitItem["101_5510"] = 0
	end

	storeLimitItem.init = true
end

function constantMgr.GetLimitItems(  )
	constantMgr.CheckLimitItemInit()
	return storeLimitItem
end

return constantMgr