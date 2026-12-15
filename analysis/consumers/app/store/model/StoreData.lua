
--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.checkBuyList = {sign = "store@checkBuyList",params = {types = " "}}
requestInfos.getList = {sign = "store@enterStore",params = {type = 0}}
requestInfos.buy = {sign = "store@buyItem",params = {storeId = 0, num = 1}}
requestInfos.refresh = {sign = "store@refresh",params = {type = 0}}



local checkRequestParams = function ( request )
	Utils.DebugLog("Store","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Store",k)
			Utils.DebugLog("Store",v)
		end
	end

end

local StoreData = class("StoreData")

function StoreData:ctor()

	self.buySuc = false

	self.validBuyListInfo = nil

	self.data = {refreshTime = 0,canRefresh = false , cost = 0}
	self.itemDatas = nil

	self.costDatas = nil

	self.item_idx = -1
end



function StoreData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end

	end

end

function StoreData:IsBuySuc(  )
	return self.buySuc
end

function StoreData:LoadCheckBuyListInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetCheckBuyListInfo(data)
		else
			self.validBuyListInfo = nil
			Utils.DebugLog("Store",recv_data.data.msg)
		end
		StoreMgr.NetWorkDidOver()
	end

	checkRequestParams(requestInfos.checkBuyList)
	Network.Send_A(requestInfos.checkBuyList.sign,requestInfos.checkBuyList.params,recv)
end

function StoreData:SetCheckBuyListInfo( info )
	self.validBuyListInfo = {}

	for k,v in pairs(info) do
		for i=1,#StoreMgr.validStoreTypes do
			if tonumber(k) == StoreMgr.validStoreTypes[i] then
				self.validBuyListInfo[i] = v
				break;
			end
		end
	end
end

function StoreData:GetValidBuyListInfo()
	return self.validBuyListInfo
end

function StoreData:LoadListDatas()

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetRefreshData(data)
			self:SetItemDatas(data.items,data.countdownTime)
			self:SetCostDatas(data.resource)
		else
			self.itemDatas = nil
			self.costDatas = nil
			self.data = {refreshTime = 0,canRefresh = false , cost = 0}
			Utils.DebugLog("Store",recv_data.data.msg)
		end
		StoreMgr.NetWorkDidOver()
	end
	self.buySuc = false
	checkRequestParams(requestInfos.getList)
	Network.Send_A(requestInfos.getList.sign,requestInfos.getList.params,recv)
end

function StoreData:SetItemDatas( datas, countdownTime)
	self.itemDatas = {}
	countdownTime = countdownTime or 0
	local idx = 0
	local maxTimes = -999
	local isShowTimesTip = false
	for i=1,#datas do
		local subData = {}
		subData.itemId = datas[i].item.itemId
		subData.type = datas[i].item.type
		subData.num = datas[i].item.num
		subData.pic = datas[i].item.pic
		subData.quality = datas[i].item.quality
		subData.name = datas[i].item.name
		subData.intro = datas[i].item.intro
		subData.introAdditional = datas[i].item.introAdditional
		subData.expireDays = datas[i].item.expireDays
		subData.price = datas[i].item.price
		subData.rare = datas[i].item.rare
		subData.heroInfo = datas[i].item.heroInfo
		subData.countdownTime = datas[i].countdownTime

		subData.boughtTimes = datas[i].boughtTimes
		subData.maxTimes = datas[i].maxTimes
		subData.storeId = datas[i].storeId
		subData.pass = datas[i].pass
		subData.limit = datas[i].limit
		subData.hasNum = datas[i].hasNum
		subData.canBuy = subData.maxTimes ~= subData.boughtTimes
		subData.chariotNotice = datas[i].chariotNotice
		if maxTimes < 0 and maxTimes ~= subData.maxTimes then
			maxTimes = subData.maxTimes
		elseif not isShowTimesTip and maxTimes > -1 and maxTimes ~= subData.maxTimes then
			isShowTimesTip = true
		end

		local data = {}
		data.itemInfo = subData

		data.buyInfo = {}
		for idx=1,#datas[i].cost do
			local subData = {}
			subData.type = datas[i].cost[idx].type
			subData.itemId = datas[i].cost[idx].itemId
			subData.num = datas[i].cost[idx].num
			subData.name = datas[i].cost[idx].name
			data.buyInfo[idx] = subData
		end

		if self:CheckStoreItem(data.itemInfo.itemId , data.itemInfo.type) then
			self.itemDatas[#self.itemDatas + 1] = data
		end
	end
	if not isShowTimesTip and maxTimes ~= 1 then
		isShowTimesTip = true
	end
	--添加新字段,用于显示次数
	if isShowTimesTip then
		local data = nil
		for i=1,#self.itemDatas do
			data = self.itemDatas[i].itemInfo
			data.isShowTimesTip = true
		end
	end

	self:SortDataBySortInfo({"storeId"},true)
end

function StoreData:SetCostDatas( datas )
	self.costDatas = {}

	for i=1,#datas do
		local data = {}
		data.type = datas[i].type
		data.itemId = datas[i].itemId
		data.num = datas[i].num
		data.name = datas[i].name
		self.costDatas[i] = data
	end
end

function StoreData:GetListDatas(  )
	return self.itemDatas,self.costDatas
end

function StoreData:RefreshData(  )
	requestInfos.refresh.params.type = requestInfos.getList.params.type

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetRefreshData(data)
			self:SetItemDatas(data.items)
			self:SetCostDatas(data.resource)
			self.buySuc = true
		else
			Utils.DebugLog("Store",recv_data.data.msg)
		end
		StoreMgr.NetWorkDidOver()
	end

	self.buySuc = false
	Network.Send_A(requestInfos.refresh.sign,requestInfos.refresh.params,recv)
end

function StoreData:SetRefreshData( data )
	self.data = {refreshTime = data.refreshTime,canRefresh =  data.canRefresh, cost = data.cost, _data = data}
end

function StoreData:GetRefreshData( )
	return self.data
end

function StoreData:LoadBuyDataByTenPray(  )

end

function StoreData:GetStoreIdByIndex( index )

	if index < 0 or not self.itemDatas then
		return
	end
	
	self.item_idx = index
	
	local data = self.itemDatas[index].itemInfo
	return data.storeId
end

function StoreData:LoadBuyData()
	local buyNum = requestInfos.buy.params.num
	Utils.DebugLog("Store","LoadBuyData",buyNum)
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:UpdateBoughtData(buyNum)
			self.buySuc = true
		else
			Utils.DebugLog("Store",recv_data.data.msg)
		end

		StoreMgr.NetWorkDidOver()
	end
	self.buySuc = false
	checkRequestParams(requestInfos.buy)
	Network.Send_A(requestInfos.buy.sign,requestInfos.buy.params,recv)
end

function StoreData:UpdateBoughtData( buyNum )
	print("`````````````UpdateBoughtData`````````````````````")

	local item_data = self.itemDatas[self.item_idx]
	local data = item_data.itemInfo
	if data.hasNum then
		data.hasNum = data.hasNum + data.num
	end
	-- print(item_data.buyInfo)
	data.boughtTimes = data.boughtTimes + buyNum
	self.buySuc = true

	data.canBuy = data.maxTimes ~= data.boughtTimes
	Utils.DebugLog("Store","UpdateBoughtData",buyNum)
	print(item_data)
	print(self.costDatas)
	for i=1,#item_data.buyInfo do
		local buyInfo = item_data.buyInfo[i]
		local cost = buyInfo.num
		print(i)
		for i=1,#self.costDatas do
			local costData = self.costDatas[i]
			if costData.type == buyInfo.type and costData.itemId == buyInfo.itemId then
				print("cost:")
				print(costData.num)
				print(cost)
				costData.num = costData.num - cost * buyNum
				break
			end
		end
	end
	print("over")
end

function StoreData:CheckValidByIndex( index )
	local left = nil
	local cost = nil
	local data = self.itemDatas[index]
	local temp = nil
	local result = true
	for i=1,#data.buyInfo do
		temp = data.buyInfo[i]
		for i=1,#self.costDatas do
			if self.costDatas[i].type == temp.type and self.costDatas[i].itemId == temp.itemId then
				left = self.costDatas[i].num

				if data.name == wolf.TranslateMgr:GetInstance():GetText("san_slg_common_diamond") then
					left = ValueModify.GetValue(ValueModify.type.diamond)
				elseif data.name == wolf.TranslateMgr:GetInstance():GetText("san_slg_common_gold") then
					left = ValueModify.GetValue(ValueModify.type.gold)
				end

				cost = temp.num

				left = left - cost
				if left < 0 then
					data = temp
					result = false
					break
				end
			end
		end
		if not result then
			break
		end
	end
	return result,cost,data.type,data
end

function StoreData:GetResourceData(  )
	local data = nil

	if self.costDatas then
		data = self.costDatas[1]
	end
	
	return data,self.costDatas
end

function StoreData:GetCurrentAndNextBuyLimitNumByIdx(  )
	return self.data.maxTimes,self.data.boughtTimes
end

function StoreData:GetLeftBuyNumByIdx( idx )
	local data = self.itemDatas[idx]
	local itemInfo = data.itemInfo
	local max = itemInfo.maxTimes
	local use = itemInfo.boughtTimes
	local left = max - use

	if max == 0 then
		left = 1
	end

	return left
end

function StoreData:SortDataBySortInfo( sortInfos , revert)
	
	if not sortInfos then
		return
	end

	local num = 1

	if revert then
		num = -1
	end

	local sortLogic = function ( t1,t2 )
		local key = nil
		local data_1,data_2 = t1.itemInfo,t2.itemInfo
		local v_1,v_2 = nil,nil
		local v_type = nil
		local result = false
		for i=1,#sortInfos do
			key = sortInfos[i]
			v_1,v_2 = data_1[key],data_2[key] 

			v_type = type(v_1)

			if v_type == "boolean" then
				if v_1 ~= v_2 then
					result = v_1 == true and true or false
					break
				end
			else
				if v_1 ~= v_2 then
					result = tonumber(v_1) * num >= tonumber(v_2) * num and true or false
					break
				end
			end
		end
		return result
	end

	table.sort( self.itemDatas, sortLogic )
end

function StoreData:GetBoughtItemIdx( )
	return self.item_idx
end

function StoreData:CheckStoreItem( item_id, item_type )
	local limit_items = require("src.app.store.model.StoreConstant").GetLimitItems()

	return not limit_items[item_type .. "_" .. item_id ]
end

return StoreData
