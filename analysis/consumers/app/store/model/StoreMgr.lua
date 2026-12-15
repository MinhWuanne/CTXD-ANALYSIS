StoreMgr = tableEx("StoreMgr",StoreMgr)

StoreMgr.ShowType = {None = 1,Dialog = 2}

function StoreMgr.Init()
	StoreMgr.allStoreType = require("src.app.store.model.StoreConstant").GetAllStoreType()
	StoreMgr.curStoreType = StoreMgr.allStoreType.none
	StoreMgr.buyType = nil
	StoreMgr.cost_type = nil
end

function StoreMgr.Free()
    StoreMgr.validStoreTypes = nil
	StoreMgr.curStoreType = StoreMgr.allStoreType.none
	StoreMgr.buyType = nil
	StoreMgr.confirmCalBack = nil
	StoreMgr.netWorkCalBack = nil
	StoreMgr.calBack = nil
	StoreMgr.cost_type = nil
end

function StoreMgr.Start(args,_type,_calBack,_idx,_path,_layout,_title,show_type,item_func)
	Utils.SetLogTagEnable("Store",true)
	if not args then
		local _view_info = nil
		if _path then
			_view_info = {}
			_view_info.path = _path
			_view_info.layout = _layout
			_view_info.title = _title
		end
		args = {_type,_calBack,_view_info,_idx,show_type,item_func}
	end
	local type = args[1]
	local calBack = args[2]
	local view_info = args[3]
	local idx = args[4]
	show_type = show_type or args[5]
	show_type = show_type or StoreMgr.ShowType.None
	item_func = item_func or args[6] 
	StoreMgr.SetEnterTypes(type)
	StoreMgr.netWorkCalBack = {}
	StoreMgr.confirmCalBack = nil
	StoreMgr.dataMgr = require("src.app.store.model.StoreData").new()
	StoreMgr.calBack = calBack
	if not view_info and  (type == StoreMgr.allStoreType.mysteryStore or type == StoreMgr.allStoreType.HeroStarStore) then
		view_info = {}
		view_info.path = "src.app.store.view.StoreMysteryView"
		view_info.layout = "mystery_store.layout"
		view_info.title = Utils.GetString("store_type_name_"..type)
	end

	if view_info then
		StoreMgr.view = require(view_info.path).new()
		UITitle.SetTitle("StoreMgr",view_info.layout,0,view_info.title)
		StoreMgr.SwitchShopType(1)
		return
	end
	StoreMgr.show_type = show_type
	if show_type == StoreMgr.ShowType.Dialog then
		PageMgr.OpenView("src.app.store.view.StoreDialogView",{StoreMgr.validStoreTypes[1]},{item_func})
		StoreMgr.SwitchShopType(1)
	elseif #StoreMgr.validStoreTypes > 0 then
		StoreMgr.view = require("src.app.store.view.StoreView").new()
		StoreMgr.view:ShowTabButton(StoreMgr.validStoreTypes,idx)
		UITitle.SetTitle("StoreMgr","store.layout",0,"title_shangdian")
	end

end

function StoreMgr.SetTargetItemId( id )
	StoreMgr.id = id
end

function StoreMgr.MatchTargetId( id )
	
	if not StoreMgr.id then
		return false
	end

	if StoreMgr.id == id then
		StoreMgr.id = nil
		return true
	end

	return false
end

function StoreMgr.Over()
    StoreMgr.validStoreTypes = nil
    StoreMgr.netWorkCalBack = nil
    StoreMgr.curStoreType = StoreMgr.allStoreType.none
    StoreMgr.dataMgr = nil
    
    if StoreMgr.view then
    	StoreMgr.view:Destory()
    end

    StoreMgr.view = nil
    StoreMgr.confirmCalBack = nil
    
    if StoreMgr.calBack then
    	StoreMgr.calBack()
    end
    
    StoreMgr.calBack = nil
end

--设置进入类型
function StoreMgr.SetEnterTypes( type )
	if type == nil then
		return
	end
	StoreMgr.validStoreTypes = require("src.app.store.model.StoreConstant").GetTypes(type)
end

function StoreMgr.SwitchShopType( idx )
	
	local target = StoreMgr.validStoreTypes[idx]
	Utils.DebugLog("Store",StoreMgr.validStoreTypes)
	if StoreMgr.curStoreType ~= target then
		StoreMgr.curStoreType = target
		StoreMgr.LoadViewInfo()

		if #StoreMgr.validStoreTypes >= 1 then
			StoreMgr.LoadViewTopButtonInfo()
		end

	end
end

--[[
	界面信息相关
]]
function StoreMgr.LoadViewInfo(  )

	local requestData = {name = "getList",type = StoreMgr.curStoreType}
	StoreMgr.dataMgr:SetRequestParams(requestData)
	StoreMgr.netWorkCalBack[#StoreMgr.netWorkCalBack + 1] = StoreMgr.TryToShowView
	StoreMgr.dataMgr:LoadListDatas()
end

function StoreMgr.TryToShowView(  )

	local  itemDatas,costDatas = StoreMgr.dataMgr:GetListDatas()
	local data = StoreMgr.dataMgr:GetRefreshData()
	if itemDatas then
		--界面操作
		StoreMgr.view:RefreshViewByDatas(costDatas,#itemDatas,data)
	end

end

function StoreMgr.LoadViewTopButtonInfo( typeList,index,calback )

	if StoreMgr.curStoreType == StoreMgr.allStoreType.mysteryStore or
		StoreMgr.curStoreType == StoreMgr.allStoreType.HeroStarStore
	then
		return
	end

	typeList = typeList or StoreMgr.validStoreTypes

	local params = {}
	params.name = "checkBuyList"
	params.types = tostring(typeList[1])
	-- for i=2,#typeList do
	-- 	params.types = params.types..","..tostring(typeList[i])
	-- end
	print("LoadViewTopButtonInfo")
	local result = {}
	for i=1,#typeList do
		Utils.DebugLog("Store","LoadViewTopButtonInfo","stroe"..tostring(typeList[i]))
		result[i] = RedPointMgr.GetStoreState("store"..tostring(typeList[i]))
		if typeList[i] == StoreMgr.allStoreType.landMineWarStore then
			result[i] = false
		end
	end
	print(result)
	Utils.DebugLog("Store","LoadViewTopButtonInfo",result)
	-- StoreMgr.dataMgr:SetRequestParams(params)
	-- StoreMgr.netWorkCalBack[#StoreMgr.netWorkCalBack + 1] = function (  )
	-- 	StoreMgr.view:ShowTopRedTip(listInfo,index)
	-- end

	-- StoreMgr.dataMgr:LoadCheckBuyListInfo()
	if calback then
		calback(result)
	elseif StoreMgr.show_type ~= StoreMgr.ShowType.Dialog then
		StoreMgr.view:ShowTopRedTip(result,index)		
	end
	
end

function StoreMgr.TryToShowTopButton( index )
	
	local listInfo = StoreMgr.dataMgr:GetValidBuyListInfo()

	if listInfo then
		StoreMgr.view:ShowTopRedTip(listInfo,index)
	end
end

function StoreMgr.GetStoreDataByIdx( idx )
	if idx < 1 then
		return
	end

	local datas = StoreMgr.dataMgr:GetListDatas()
	local data = datas[idx]

	return data
end

--[[
	购买相关
]]

function StoreMgr.TryToBuyItemByIndex( index )
	if index < 1 then
		return
	end

	local tipStatue = 0

	local leftTimes = StoreMgr.dataMgr:GetLeftBuyNumByIdx(index)

	--次数检查
	if leftTimes < 1 then
		return
	end

	local isLeft,cost,cost_type,cost_data = StoreMgr.dataMgr:CheckValidByIndex(index)
	Utils.DebugLog("Store","BUYTYP")
	Utils.DebugLog("Store",cost_type)
	
	if StoreMgr.curStoreType == StoreMgr.allStoreType.mysteryStore then
		isLeft = true
	end 
	
	--货币充足检查
	if not isLeft then
		StoreMgr.view:ShowTipsByIdx(1,cost,nil,cost_type,cost_data)
		StoreMgr.confirmCalBack = StoreMgr.ShowChargeView
		return
	elseif cost_type == 1 and not StoreMgr.cost_type then
		StoreMgr.confirmCalBack = function ( ... )
			StoreMgr.Buy(index)
		end
		StoreMgr.view:ShowTipsByIdx(4,cost)
		return 
	end

	if StoreMgr.curStoreType == StoreMgr.allStoreType.landMineWarStore 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.gossipStore 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.GloryStore 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceArena 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceNationTask 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceNationTaskET
		or StoreMgr.curStoreType == StoreMgr.allStoreType.chariotStore
		or StoreMgr.curStoreType == StoreMgr.allStoreType.GoldSoul  
		or StoreMgr.curStoreType == StoreMgr.allStoreType.ArenaCelebrateStore 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.GreenSuits 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.BuleSuits 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.PurpleSuits 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.OrangeSuits 
		or StoreMgr.curStoreType == StoreMgr.allStoreType.RedSuits then
		local datas,cost_info = StoreMgr.dataMgr:GetListDatas()
		local item_info = clone(datas[index].itemInfo)
		cost_info = clone(cost_info)
		item_info.prices = {}
		for i=1,#cost_info do
			if datas[index].buyInfo[i] then
				cost_info[i].type = datas[index].buyInfo[i].type
				cost_info[i].itemId = datas[index].buyInfo[i].itemId
				cost_info[i].name = datas[index].buyInfo[i].name
				item_info.prices[i] = datas[index].buyInfo[i].num
			else
				cost_info[i] = nil
			end
		end
		
		local calBack = StoreMgr.RefreshBuyNum
		local request_func = function ( type,id,num,calBack )
			StoreMgr.Buy(index,num,calBack)
		end
		PageMgr.OpenView("src.app.store.view.StoreBuyNumCheckView",{item_info,cost_info,calBack,nil,request_func})
		return
	end

	StoreMgr.Buy(index)
	--执行
	-- StoreMgr.view:ShowBuyItemInfoByIdx(index)
end

function StoreMgr.Buy( idx,times,calBack )
	
	calBack = calBack or StoreMgr.RefreshBuyNum
	StoreMgr.netWorkCalBack[#StoreMgr.netWorkCalBack + 1] = calBack

	local storeId = StoreMgr.dataMgr:GetStoreIdByIndex(idx)

	local params = {}
	params.name = "buy"
	params.storeId = storeId
	params.num = times or 1

	StoreMgr.dataMgr:SetRequestParams(params)

	StoreMgr.dataMgr:LoadBuyData()
end

function StoreMgr.SetDefaultBuyType(type)
	StoreMgr.cost_type = type
end


function StoreMgr.RefreshBuyNum()
	
	if not StoreMgr.dataMgr then
		return
	end

	if StoreMgr.curStoreType == StoreMgr.allStoreType.tokenStore then
		if StoreMgr.dataMgr:IsBuySuc() then
			StoreMgr.LoadViewInfo()
		end
		return
	end

	if StoreMgr.dataMgr:IsBuySuc() then
		--界面操作
		local index = StoreMgr.dataMgr:GetBoughtItemIdx()
		StoreMgr.view:ShowStoreItem(nil,index)
		local left = StoreMgr.dataMgr.costDatas
		StoreMgr.view:ShowCurrencyByNum(left)
	end

end

function StoreMgr.TryToRefrshView( ignore )
	local data = StoreMgr.dataMgr:GetRefreshData()

	if not data.canRefresh then
		StoreMgr.view:ShowTipsByIdx(3,nil,"store_refresh_limit_tip")
		StoreMgr.confirmCalBack = function ( ... )
			--StoreMgr.view:HideBuyTips()
		end
		return
	end


	local left = ValueModify.GetValue(ValueModify.type.diamond)
	local cost = data.cost

	if not ignore and left < cost then
		StoreMgr.view:ShowTipsByIdx(1,cost)
		return
	end

	--默认检查
	if not StoreMgr.buyType then
		StoreMgr.confirmCalBack = function ( ... )
			--StoreMgr.view:HideBuyTips()
			-- StoreMgr.setDefaultBuyType(true)
			StoreMgr.RefreshView()
		end
		StoreMgr.view:ShowTipsByIdx(2,cost)
		return
	end

	--刷新
	StoreMgr.RefreshView()
end


function StoreMgr.RefreshView()
	StoreMgr.netWorkCalBack[#StoreMgr.netWorkCalBack + 1] = StoreMgr.TryToShowRefreshEffects
	StoreMgr.dataMgr:RefreshData()
end

function StoreMgr.TryToShowRefreshEffects(  )

	if StoreMgr.dataMgr:IsBuySuc() then
		--界面操作
		StoreMgr.TryToShowView()
		StoreMgr.view:ShowRefreshEffects()
	end

	
end

function StoreMgr.ShowChargeView()


end

function StoreMgr.NetWorkDidOver()
	local cal = StoreMgr.netWorkCalBack[1]
	if cal then
		table.remove(StoreMgr.netWorkCalBack,1)
		cal()
	end
end

function StoreMgr.ConfirmCal()
	StoreMgr.confirmCalBack()
	StoreMgr.confirmCalBack = nil
end

function StoreMgr.GetCostInfo( )
	return StoreMgr.dataMgr:GetResourceData()
end

--外部调用的函数

function StoreMgr.SetTips( tips )
	if StoreMgr.view then
		StoreMgr.view:SetTips(tips)
	end	
end

function StoreMgr.OpenDialogStoreView( type,_calBack,item_func )
	StoreMgr.calBack = function ( ... )
		StoreMgr.dataMgr = nil
		if _calBack then
			_calBack()
		end
	end
	StoreMgr.SetEnterTypes(type)
	StoreMgr.netWorkCalBack = {}
	StoreMgr.confirmCalBack = nil
	StoreMgr.show_type = StoreMgr.ShowType.Dialog
	StoreMgr.dataMgr = require("src.app.store.model.StoreData").new()
	PageMgr.OpenView("src.app.store.view.StoreDialogView",{StoreMgr.validStoreTypes[1]},{item_func})
	StoreMgr.SwitchShopType(1)
end

--获得商店枚举
function StoreMgr.GetAllStoreType(  )
	return StoreMgr.allStoreType
end

--刷新红点
function StoreMgr.RefreshStoreRp()
	if PageMgr.GetCurMgrName() == "StoreMgr" then
		StoreMgr.LoadViewTopButtonInfo()
	end
end