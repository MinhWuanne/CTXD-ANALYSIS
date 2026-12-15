--辅助UI解锁功能
require "src.app.upgrade.UnLock"
UnLockMgr = tableEx("UnLockMgr",UnLockMgr)

--布局位置
UnLockMgr.CR = 1   --中间
UnLockMgr.RT = 2   --右上

UnLockMgr.FTIP_LEVEL = 25 --友情提示解锁等级 
UnLockMgr.STIP_LEVEL = 20 --软性提示


function UnLockMgr.Init()
    --服务器已经解锁的列表
    UnLockMgr.unlklist = {}
    --注册解锁监听按钮列表
    UnLockMgr.regtlist = {}
    UnLockMgr.unlkcfg  = Config.GetData("func")
end

function UnLockMgr.Free()
    local cnt = table.GetN(UnLockMgr.regtlist)
    for i=cnt,1,-1 do
        local item = UnLockMgr.regtlist[i] 
        if item then
            item:UnActive()
            item = nil
            UnLockMgr.regtlist[i] = nil
        end
    end
    UnLockMgr.regtlist = {}
    UnLockMgr.unlklist = {}
    UnLockMgr.unlkcfg  = {}
end

--初始化解锁列表
function UnLockMgr.InitList( list )
    UnLockMgr.unlklist = list
end

--服务器解锁推送
--data:data.num == funcid
function UnLockMgr.push(data)
    -- WLog("服务器解锁推送",data)
    for m,node in pairs(UnLockMgr.regtlist) do
        UnLockMgr.DelLockMark(node,data.num)
    end
    table.insert(UnLockMgr.unlklist,{funcId = data.num})

    -- 任务监听
    if UnLock.TASK == data.num or UnLock.GXRW == data.num then
        MissionMgr.JudgeUnLock()
    end

    if PageMgr.IsInWorldScene() then
        --部队头像更新
        WHandMgr.Update()
        --城池事件
        WEvtMgr.UnlockPush()
    end
    --主页解锁推送
    MainUI.UnlockPush()
    --声东击西推送
    if UnLockMgr.GetUnLockState(UnLock.SDJX) == true then
        WZdrwMgr.UnlockPush()
    end
end

--获取当前解锁描述
function UnLockMgr.GetUnLockDesc(funcid)
    for k,item in pairs(UnLockMgr.unlkcfg) do
        if tonumber(item.func_id) == funcid then
            return item.conditions
        end
    end
    return nil
end

--获取解锁状态
function UnLockMgr.GetUnLockState(funcid)
    if funcid == -1 then return true end
    for k,v in pairs(UnLockMgr.unlklist) do
        if v.funcId == funcid then
            return true
        end
    end
    return false
end

--判断是否解锁,未解锁弹出提示
function UnLockMgr.GetUnLockStateMsg(funcid)
    if not UnLockMgr.GetUnLockState(funcid) then
        MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(funcid))
        return false
    end
    return true
end

--按钮添加解锁(解锁状态和提示)
--btn    :枷锁的btn
--funcid :枷锁的任务
--func   :btn点击回调
--parm   :枷锁的布局位置
--visible:锁图标是否可见
function UnLockMgr.AddBtnEventLua(btn,funcid,func,parm,visible)
    local function PushButton(event)
        if UnLockMgr.GetUnLockState(funcid) then
            if func then func(event) end
        else
            MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(funcid))
        end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,PushButton)
    local visible = visible == nil and true or false
    if (not UnLockMgr.GetUnLockState(funcid)) and visible then
        UnLockMgr.SetLockMark(btn,funcid,parm)
    end
end

--页签添加解锁
--tab :枷锁的tab
--fids:枷锁任务列表(不需要解锁填-1)
--func:btn点击回调
--parm:枷锁的布局位置
function UnLockMgr.AddTabEventLua(tab,fids,func,parm)
    local function TabsChange(event)
        local tabid  = event:GetData_int() + 1
        local funcid = fids[tabid]
        if UnLockMgr.GetUnLockState(funcid) then
            if func then func(event) end
        else
            MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(funcid) or "")
            tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change,function () 
                tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change,TabsChange)
            end)
            tab:SetTab(tab:GetLastTab())
        end
    end
    tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change,TabsChange)

    local tabcnt = tab:GetTabNum()
    for i=1,tabcnt do
        if not UnLockMgr.GetUnLockState(fids[i]) then
            UnLockMgr.SetLockMark(tab:GetTabControl(i-1),fids[i],parm)
        end
    end
end

--设置锁标记
--node:节点
--parm:布局参数
function UnLockMgr.SetLockMark(node,funcid,parm)
    local mark = display.newFrame()
    mark:NotReleaseByParent()
    mark:SetAnchorPoint(cc.p(0.5, 0.5))
    mark:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
    mark:SetFrame("common_suoding_suo")
    mark:SetLocalScale(0.7)

    local rect1 = node:GetRect()
    local rect2 = mark:GetRect()

    if parm == UnLockMgr.CR then
		mark:SetLocalPos(cc.p(rect1.w/2,rect1.h/2)) 	
    else
        mark:SetLocalPos(cc.p(rect1.w-rect2.w*0.7,rect1.h-rect2.h/2))    	
    end
    mark:SetNodeName(tostring(funcid))
    node:AddChild(mark)
    table.insert(UnLockMgr.regtlist,mark)
end

--删除锁
--node:节点
function UnLockMgr.DelLockMark(node,funcid)
    for k,mark in pairs(UnLockMgr.regtlist) do
        if mark:GetNodeName() == tostring(funcid) then
            mark:UnActive()
            mark = nil
            UnLockMgr.regtlist[k] = nil
        end
    end
end

--获取当前还未解锁队伍
function UnLockMgr.GetUnLockArmyId()
    if not UnLockMgr.GetUnLockState(UnLock.TEAM2) then
        return 2
    end
    if not UnLockMgr.GetUnLockState(UnLock.TEAM3) then
        return 3
    end
    return 0
end



---------------------------提供外部主动调用加减锁（不在UnLocakMgr统一管理）----------------------------
--设置锁标记
--node:节点
--parm:布局参数
function UnLockMgr.AddLockMark(node,funcid,parm)
    local mark = node:GetChildByName(tostring(funcid..'-'..funcid))
    if not mark then
        local mark = display.newFrame()
        mark:SetAnchorPoint(cc.p(0.5, 0.5))
        mark:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        mark:SetFrame("common_suoding_suo")
        mark:SetLocalScale(0.7)

        local rect1 = node:GetRect()
        local rect2 = mark:GetRect()

        if parm == UnLockMgr.CR then
            mark:SetLocalPos(cc.p(rect1.w/2,rect1.h/2))     
        else
            mark:SetLocalPos(cc.p(rect1.w-rect2.w*0.7,rect1.h-rect2.h/2))       
        end
        mark:SetNodeName(tostring(funcid..'-'..funcid))
        node:AddChild(mark)
    end
end

--删除锁
--node:节点
function UnLockMgr.RemoveLockMark(node,funcid)
    local mark = node:GetChildByName(tostring(funcid..'-'..funcid))
    if mark then
        mark:UnActive()
        mark = nil
    end
end