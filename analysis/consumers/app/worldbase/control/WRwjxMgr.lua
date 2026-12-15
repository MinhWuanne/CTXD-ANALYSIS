--世界任务教学
WRwjxMgr = WRwjxMgr or {}
WRwjxMgr.__name = "WRwjxMgr"

function WRwjxMgr.Init()
	local list = Config.GetData("task")
	WRwjxMgr.rwjxcfg = {} 
	for k,item in pairs(list) do
		if item.type == "14" then 
			WRwjxMgr.rwjxcfg[item.id] = item
		end
	end

	WRwjxMgr.indexId  = nil
	WRwjxMgr.rwjxlist = {}
	WRwjxMgr.running  = false 
end

function WRwjxMgr.Free()
	WRwjxMgr.FreeRwjxList()
	WRwjxMgr.rwjxcfg  = {}
	WRwjxMgr.rwjxlist = {}
	WRwjxMgr.running  = false 
	WRwjxMgr.indexId  = nil
	if WRwjxMgr.timer then
        WRwjxMgr.timer:TimerOver()
        WRwjxMgr.timer = nil
	end
end

function WRwjxMgr.Start()
	WRwjxMgr.curstate = false
	WRwjxMgr.CheckLevel()
end

function WRwjxMgr.Over()
	if WRwjxMgr.timer then
        WRwjxMgr.timer:TimerOver()
        WRwjxMgr.timer = nil
	end
	if WRwjxMgr.curmodel then
		WRwjxMgr.curmodel:Free()
	end
	WRwjxMgr.CloseLight()
	WRwjxMgr.curmodel = nil
	WRwjxMgr.curstate = false
end

function WRwjxMgr.Intent()
	WRwjxMgr.CheckShow(WRwjxMgr.IsCanShow())
end

function WRwjxMgr.SetVisible(visible)
	if WRwjxMgr.curmodel then
		-- print("XP:SetVisible:"..tostring(WRwjxMgr.curstate).." "..tostring(visible))
		if visible == true and WRwjxMgr.curstate == true and WRwjxMgr.IsCanShow() == true then
			WRwjxMgr.curmodel:PlayShow()
		else
			WRwjxMgr.curmodel:PlayHide()
		end
	end
end

function WRwjxMgr.InitRwjxList(guidetask)
	if guidetask == nil then return end
	WRwjxMgr.indexId = guidetask.taskId
	local id = tostring(guidetask.taskId)

	if WRwjxMgr.curmodel and WRwjxMgr.curmodel:IsSameId(id) == true then
		WRwjxMgr.curmodel:UpdateProgress(guidetask)
	else
		table.insert(WRwjxMgr.rwjxlist,1,WRwjxModel.new(guidetask,WRwjxMgr.rwjxcfg[id]))
		WRwjxMgr.CheckShow(WRwjxMgr.IsCanShow())
	end
end

function WRwjxMgr.FreeRwjxList()
	WRwjxMgr.rwjxlist = {}
	for k,list in pairs(WRwjxMgr.rwjxlist) do
		for k,wmodel in pairs(list) do
			wmodel:Free()
		end
	end
	WRwjxMgr.rwjxlist = {}
	WRwjxMgr.running  = false 
end

function WRwjxMgr.PushRwjxMsg(guidetask)
	WRwjxMgr.InitRwjxList(guidetask)
end

function WRwjxMgr.CheckLevel()
	if ValueModify.GetValue(ValueModify.type.player_lv) >= 20 then
		WRwjxMgr.FreeRwjxList()
	end
end

function WRwjxMgr.CheckShow(canshow)
	if table.nums(WRwjxMgr.rwjxlist) > 0 then
		if PageMgr.IsInWorldMgr() and WUIMgr.UIBM1 then
			if WRwjxMgr.running == false then
				WRwjxMgr.running = true
				
				local wmodel = table.remove(WRwjxMgr.rwjxlist)
				if wmodel:IsSameId(WRwjxMgr.indexId) ~= true then
					wmodel:AutoPlay(function ()
						WRwjxMgr.running = false
						WRwjxMgr.curmodel = nil
						WRwjxMgr.CheckShow()
					end)
				else
					if WRwjxMgr.curmodel then
						WRwjxMgr.curmodel:PlayHide(function ( ... )
							wmodel:PlayShow()
							WRwjxMgr.curmodel = wmodel
							WRwjxMgr.curstate = true
							WRwjxMgr.running  = false
						end)
					else
						if canshow == true then
							wmodel:PlayShow()
						else
							if canshow == nil then
								wmodel:PlayShow()
							end
						end
						WRwjxMgr.curmodel = wmodel
						WRwjxMgr.curstate = true
						WRwjxMgr.running  = false
					end
				end
			end
		end
	else
		if canshow == nil then
			if WRwjxMgr.curmodel then
				WRwjxMgr.curmodel:Free()
			end
			WRwjxMgr.curmodel = nil
			WRwjxMgr.running = false
		end
	end
end

function WRwjxMgr.GetGoBtn()
	if WRwjxMgr.curmodel then
		return WRwjxMgr.curmodel:GetGoBtn()
	end
	return nil
end

function WRwjxMgr.ShowLight()
	local gobtn = WRwjxMgr.GetGoBtn()
	if gobtn == nil then return end
	local scbtn = MainUI.GetSearchBtn()
	if scbtn == nil then return end

	WRwjxMgr.CloseLight()
	local rect = gobtn:GetAABBRect()
    local fm   = cc.pAdd(cc.p(rect.x, rect.y), cc.p(rect.w / 2, rect.h / 2))
	local rect = scbtn:GetAABBRect()
    local to   = cc.pAdd(cc.p(rect.x, rect.y), cc.p(rect.w / 2, rect.h / 2))

	WRwjxMgr.particle = display.newParticle()
    WRwjxMgr.particle:SetFileInfo("Data/Art/Particle/jinglian.particle")
    WRwjxMgr.particle:SetParticle("jinglian")

    display.getRootTop():AddChild(WRwjxMgr.particle)
    WRwjxMgr.particle:SetWorldPos(fm)

    local move = wolf.DoMoveTo:Create(0.7, display.getRootTop():PosWorld2Local(to))
    move:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        WRwjxMgr.particle:StopSystem()
    end)
    local delay = wolf.DoDelayTime:Create(1)
    delay:AddEventLua(Evt.Evt_Core_DoAction_Over, WRwjxMgr.CloseLight)
    WRwjxMgr.particle:RunAction(wolf.DoSequence:Create(move, delay))
end

function WRwjxMgr.CloseLight()
	if WRwjxMgr.particle then
    	WRwjxMgr.particle:LeaveParent()
    	WRwjxMgr.particle:UnActive()
    	WRwjxMgr.particle = nil
	end
end

function WRwjxMgr.IsCanShow()
	local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	if lv > 11 and lv < 20 then
		if MainUI.IsVisible() == false then
			-- print("XP: IsCanShow-MainUI HIDE")
			return false
		end
		if WDragMgr.IsVisible() == true then
			-- print("XP: IsCanShow-WDragMgr Show")
			return false
		end
		if WRydMgr.IsHaveRydInWld()  == true then
			-- print("XP: IsCanShow-当前世界上有软引导")
			return false
		end
		if WArmyMgr.IsAllArmyIdel()  == false then
			-- print("XP: IsCanShow-当前世界部队不都是空闲状态")
			return false
		end
		-- print("XP: IsCanShow-可以显示")
		return true
	end

	if lv == 11 then
		return true
	end

	return false
end

function WRwjxMgr.CheckRwjx()
	if WRwjxMgr.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(WRwjxMgr.timer)
        WRwjxMgr.timer = nil
	end
	if WRwjxMgr.IsCanShow() == true then
		WRwjxMgr.timer = Utils.Delay(function()
			WRwjxMgr.timer = nil
			if WRwjxMgr.IsCanShow() then
				WRwjxMgr.curstate = true
				WRwjxMgr.SetVisible(true)
				-- print("XP:CheckRwjx 倒计时执行")
			else
				-- print("XP:CheckRwjx1 倒计时被打断")
				WRwjxMgr.SetVisible(false)
			end
		end,3)
	else
		-- print("XP:CheckRwjx2 倒计时被打断")
		WRwjxMgr.SetVisible(false)
	end
end

function WRwjxMgr.DoClick()
	WRwjxMgr.curstate = false
	WRydMgr.CloseRwjxRyd("WRwjxModel")
	MainUI.ShowSsdcRyd()
end

function WRwjxMgr.Test()
	local guidetask = {
		taskType=14,
		completed=false,
		taskVid=48626,
		taskId=15003,
		requestList = {
			[1] = {
				completed=false,
			    requestId=1,
			    currVal=8,
			    requestName="AAAAAAAAAAAAA",
			    needVal=45,
			}
		}
	}
	WRwjxMgr.PushRwjxMsg(guidetask)
end

function WRwjxMgr.Test1()
	local guidetask = {
		taskType=14,
		completed=false,
		taskVid=48626,
		taskId=15004,
		requestList = {
			[1] = {
				completed=false,
			    requestId=1,
			    currVal=1,
			    requestName="AAAAAAAAAAAAA",
			    needVal=46,
			}
		}
	}
	WRwjxMgr.PushRwjxMsg(guidetask)
end
