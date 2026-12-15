WorkShopMgr = tableEx("WorkShopMgr",WorkShopMgr)

function WorkShopMgr.Init( )
	WorkShopMgr.dataMgr = nil
	WorkShopMgr.view = nil
	WorkShopMgr.queMgr = require "src.app.workshop.model.WorkShopNetWorkQue"
end

function WorkShopMgr.Free( )
	WorkShopMgr.dataMgr = nil
	if WorkShopMgr.view then
		WorkShopMgr.view:Destory()
	end
	WorkShopMgr.view = nil
	WorkShopMgr.queMgr.Clear()
	WorkShopMgr.queMgr = nil
end

function WorkShopMgr.Start( )
	WorkShopMgr.dataMgr = require("src.app.workshop.model.WorkShopData").new()
	WorkShopMgr.view = require("src.app.workshop.view.WorkShopView").new()
	WorkShopMgr.networkQueue,WorkShopMgr.netId = WorkShopMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("WorkShopMgr","chariot_cast.layout",1,"chariot")
	WorkShopMgr.LoadView()
	WorkShopMgr.func_id = func_id
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
end

function WorkShopMgr.Over( )
	if WorkShopMgr.view then
		WorkShopMgr.view:Destory()
	end
	WorkShopMgr.view = nil
	WorkShopMgr.dataMgr = nil
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
    WorkShopMgr.networkQueue = WorkShopMgr.queMgr.ClearNetWorkQue()
    WorkShopMgr.netId = -1
end

function WorkShopMgr.LoadView( callBack )
	callBack = callBack or WorkShopMgr.TryToShowView
	WorkShopMgr.networkQueue[#WorkShopMgr.networkQueue + 1] = callBack
	WorkShopMgr.dataMgr:LoadListDatas(WorkShopMgr.netId)
end

function WorkShopMgr.TryToShowView( )
	local viewDatas = WorkShopMgr.dataMgr:GetListDatas()
	if viewDatas then

		WorkShopMgr.view:RefreshView(viewDatas)
		GuideMgr.CheckShow()
	end
end

function WorkShopMgr.TryToShowOtherChips(  )
	WorkShopMgr.networkQueue[#WorkShopMgr.networkQueue + 1] = WorkShopMgr.ShowOtherChips
	WorkShopMgr.dataMgr:LoadChipGroups(WorkShopMgr.netId)
end

function WorkShopMgr.ShowOtherChips(  )
	local datas = WorkShopMgr.dataMgr:GetChipGroupsDatas()
	if datas then
		WorkShopMgr.view:OpenSelectsView(datas)
	end
end



function WorkShopMgr.TryToChangeChip( chipId )
	local requestData = {name = "changeComponentDropGroup",groupId = chipId}
    WorkShopMgr.dataMgr:SetRequestParams(requestData)
    WorkShopMgr.networkQueue[#WorkShopMgr.networkQueue + 1] = WorkShopMgr.ChangeChip
    WorkShopMgr.dataMgr:ChangeChip(WorkShopMgr.netId)
end

--设置Box是否可以移动
function WorkShopMgr.ChangeChip( )
	local isChange = WorkShopMgr.dataMgr:IsChangeSucc()
	if isChange then
		MessageInfo.ShowMsgError("chariot_cast_exchange_succ")
		WorkShopMgr.LoadView()
	end
end

function WorkShopMgr.GetCastIdx(  )
	return WorkShopMgr.cast_idx
end

function WorkShopMgr.GetLeftTimes( idx )
	idx = idx or WorkShopMgr.cast_idx
	local datas = WorkShopMgr.dataMgr:GetListDatas()
	local data = datas[idx]
	local left = data.vipMaxNum + data.freeNum - data.buyNum
	return left
end

function WorkShopMgr.TryToCasting( idx, times )
	idx = idx or WorkShopMgr.cast_idx
	times = times or 1
	WorkShopMgr.cast_idx = idx
	local can_cast,cost = WorkShopMgr.CheckCost(idx,times,true)
	if not can_cast then
		return
	end

	local function Cast( ... )
		local datas = WorkShopMgr.dataMgr:GetListDatas()
		local data = datas[idx]
		local requestData = {name = "sacrifice",["type"] = data.type,["times"] = times}
	    WorkShopMgr.dataMgr:SetRequestParams(requestData)
	    WorkShopMgr.networkQueue[#WorkShopMgr.networkQueue + 1] = WorkShopMgr.ShowCastingRewards
	    WorkShopMgr.dataMgr:RequestCasting(WorkShopMgr.netId)
	end

	local cost_types = {
				CostLimitMgr.Type.CastingCar,
				CostLimitMgr.Type.CastingCarMaterial
			}

	CostLimitMgr.CostDiamond(cost_types[idx], cost, Cast)
	
end

local prayBuyStatue = {free = 0,needCost = 1,unPay = 2,unBuy = 3}
function WorkShopMgr.SetDefaultBuyType( type )
	WorkShopMgr.buyType = type
end

function WorkShopMgr.CheckCost( idx,times,onlyData )
	idx = idx or WorkShopMgr.cast_idx
	print("CheckCost")
	local datas = WorkShopMgr.dataMgr:GetListDatas()
	local data = datas[idx]
	local leftCastNum = data.vipMaxNum + data.freeNum - data.buyNum
	local statue = 0
	local cost = 0
	
	if data.freeNum < times then
		if times > 1 then
			cost = data.fivePrayCost
		else
			cost = data.diamond
		end
	end
	local real_cost = cost
	if cost > 0 then
		--显示操作
		local left = ValueModify.GetValue(ValueModify.type.diamond) - cost
		print("_____________________WorkShopMgr.CheckCost____________________________")
		statue = prayBuyStatue.needCost

		if left < 0 then
			statue = 2
			leftCastNum  = math.max(1,leftCastNum)
		--选确认后一次，就不用再提示花费
		elseif WorkShopMgr.buyType then
			cost = 0
		end
	end
	local extern = nil
	if leftCastNum < times then
		print("Catch Ext")
		print(data)
		extern 	   = {}
		extern.cur = data.vipMaxNum
		extern.next = data.nextVipMaxNum
		extern.next_lv = data.nextHigherVip
		statue = 3
		cost = 1
	end
	if cost == 0 then
		return true,real_cost,data.freeNum
	else
		if not onlyData then
			WorkShopMgr.view:ShowTipsByStatue(statue,cost,extern,times,idx)
		end
		return statue ~= 2,real_cost,data.freeNum
	end
end

function WorkShopMgr.ShowCastingRewards( )
	local rewards = WorkShopMgr.dataMgr:GetCastingRewards()
	if rewards then
		local callBack = function ( ... )
			WorkShopMgr.TryToShowView()
			WorkShopMgr.view:ShowRewards(rewards)
		end
		
		WorkShopMgr.LoadView(callBack)
	end
end

function WorkShopMgr.ShowVIPView()
	wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
            PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
        end, 0.25, true)
end

function WorkShopMgr.NetWorkDidEnd( net_id )
	print("WorkShopMgr.NetWorkDidEnd")
	print(WorkShopMgr.netId)
	print(net_id)
	if net_id ~= WorkShopMgr.netId then
		return
	end

	if WorkShopMgr.networkQueue[1] then
        local operate = WorkShopMgr.networkQueue[1]
        table.remove(WorkShopMgr.networkQueue,1)
        operate()
    end
end
