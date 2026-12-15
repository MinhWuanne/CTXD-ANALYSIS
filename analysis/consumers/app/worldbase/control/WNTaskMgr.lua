
WNTaskMgr = WNTaskMgr or {}
WNTaskMgr.__name = "WNTaskMgr"

require("src.app.nationTaskUI.NationTaskUIMgr")
--
WNTaskMgr.STATE = {
    NONE  = 0,
    BEGAN = 1,
    DOING = 2,
    OVER  = 3,
}

function WNTaskMgr.Init()
    WNTaskMgr.ui_tjxr = nil
    WNTaskMgr.ui_kjkt = nil     
    WNTaskMgr.ui_mzrq = nil
    WNTaskMgr.ui_gscc = nil
    WNTaskMgr.task_id = 0
    WNTaskMgr.MZRQ_NEED_STONE = 3000
    WNTaskMgr.is_carring = false
    Utils.SetLogTagEnable( "WNTaskMgr",true )
    WNTaskMgr.nationTaskData = nil
    --
    WNTaskMgr.nationTaskCtrl = require("src.app.nationTask.ctrl.NationTaskCtrl").new()
    WNTaskMgr.nationTaskCtrl:Start()
    --
    WNTaskMgr.nationTaskData = require("src.app.nationTask.model.NationTaskData").new()
    WNTaskMgr.nationTaskData:Start()

    NationTaskUIMgr.Init()
end

function WNTaskMgr.Free()
    if WNTaskMgr.nationTaskCtrl then
        WNTaskMgr.nationTaskCtrl:Over()
        WNTaskMgr.nationTaskCtrl = nil
    end
    if WNTaskMgr.nationTaskData then
        WNTaskMgr.nationTaskData:Over()
        WNTaskMgr.nationTaskData = nil
    end
    --
    WNTaskMgr.Over()
    WNTaskMgr.task_id = 0
    WNTaskMgr.is_carring = false
    --
    NationTaskUIMgr.Free()
end

function WNTaskMgr.Start()
    NationTaskUIMgr.Start()
end

function WNTaskMgr.Over()
    --
    WNTaskMgr.task_id = 0
    WNTaskMgr.tasklist = nil
    --
    NationTaskUIMgr.Over()
end

function WNTaskMgr.Update(_delta)
end

function WNTaskMgr.UpdatePos()
     -- WViewMgr.NTNd:SetLocalPos(WViewMgr.GetMapPos())
end

function WNTaskMgr.InitTask(data)
    if not data then
        MainUI.HideNationTasks()
        WNTaskMgr.nationTaskCtrl:ClearTask()
        WNTaskMgr.is_carring = false
        MainUI.SetTokenVisible(false)
        return
    else
        WNTaskMgr.is_carring = true
        MainUI.SetTokenVisible(true)
        --
        MainUI.ShowNationTasks()
    end

    if PageMgr.IsInWorldScene() == false and PageMgr.IsInCrossScene() == false and PageMgr.IsInEptScene() == false and PageMgr.IsInCFTScene() == false then return end
    local type = data.taskId
    if data["taskData"..type] == nil then return end
    --
    if WNTaskMgr.nationTaskData then
        WNTaskMgr.nationTaskData:FormatNTInfo(data)
    end
    --
    NationTaskUIMgr.SetNTCurTurn(data["taskData"..data["taskId"]]["turn"])
    WNTaskMgr.InitWorldTips(data)
    if not data then 
        return
    else
        MissionMgr.GetNationTaskInfo(data)
        WNTaskMgr.ReqEdict()
    end
end

function WNTaskMgr.GetTaskList()
    return WNTaskMgr.tasklist
end

function WNTaskMgr.FreeTasks()
    MainUI.HideNationTasks()
    WNTaskMgr.nationTaskCtrl:ClearTask()
    WNTaskMgr.is_carring = false
    RMsgMgr.OnNationTaskState(WTag.NATION_TASK_END)
    MainUI.SetTokenVisible(false)
end

function WNTaskMgr.InitTasks()
    WNTaskMgr.is_carring = true
    RMsgMgr.OnNationTaskState(WTag.NATION_TASK_BGN)
    MainUI.SetTokenVisible(true)
    MainUI.ShowNationTasks()
end

function WNTaskMgr.InitWorldTips(data)
    WNTaskMgr.tasklist = data
    --
    local ui_root = MainUI.GetNationTask()
    --
    if not data then
        WNTaskMgr.FreeTasks()
        return
    else
        local info = data["taskData" .. data["taskId"]]
        if info.taskState == 0 or info.taskState == 3 then
            WNTaskMgr.is_carring = false
            RMsgMgr.OnNationTaskState(WTag.NATION_TASK_END)
        end
        WNTaskMgr.InitTasks()
    end

    local info = data["taskData" .. data["taskId"]]
    WNTaskMgr.SetRedPointDatas("task", info)
    MainUI.SwitchMissionUI()
    --
    WNTaskMgr.task_id = data["taskId"]
    --
    local ui_root_gscc = wolf.UnitUIMgr:GetUINode(ui_root, "gscc")
    ui_root_gscc:Hide()
    --
    local ui_root_tjxr = wolf.UnitUIMgr:GetUINode(ui_root, "tjxr")
    ui_root_tjxr:Hide()    
    --
    if 0 == info["taskState"] then
        Utils.DebugLog("WNTaskMgr","InitWorldTips taskState == 0")
        --
        MainUI.HideNationTasks()
        WNTaskMgr.nationTaskCtrl:ClearTask()
        return
    elseif 1 == info["taskState"] then
        --
    elseif 2 == info["taskState"] then
        --
    elseif 3 == info["taskState"] then
        --
    end
    --
    local edict_root = wolf.UnitUIMgr:GetUINode(ui_root, "edict")
    if WTag.TASK_GSCC == data["taskId"] or WTag.TASK_SDGS == data["taskId"] then
        edict_root:SetLocalPos(cc.p(edict_root:GetLocalPos().x, -67))
    elseif WTag.TASK_TJXR == data["taskId"] or WTag.TASK_CROSS_TJXR == data["taskId"] or WTag.TASK_CROSS_YZ == data["taskId"] then
        edict_root:SetLocalPos(cc.p(edict_root:GetLocalPos().x, -79))
    else
        edict_root:SetLocalPos(cc.p(edict_root:GetLocalPos().x, 18))
    end
    WNTaskMgr.nationTaskCtrl:ShowSimpleView(data)
end

-- 国家任务开始、轮次变化及结束时推送
function WNTaskMgr.NationTaskChange(data)
    print("NationTaskChange")
    --
    if WNTaskMgr.nationTaskData then
        WNTaskMgr.nationTaskData:FormatNTInfo(data)
    end
    --
    WNTaskMgr.InitWorldTips(data)
end

-- 国家任务单轮任务变化推送
function WNTaskMgr.NationTaskRequestChange(data)
end

-- 国家任务结束
function WNTaskMgr.NationTaskEnd(data, push_name)
    WNTaskMgr.is_carring = false
    MainUI.SetTokenVisible(false)
    RMsgMgr.OnNationTaskState(WTag.NATION_TASK_END)
end

function WNTaskMgr.NationSDZTaskChange(data)
    if data.quickObj then
        if WNTaskMgr.ntUICtrl then
            WNTaskMgr.ntUICtrl:ShowSDZChnView(data.quickObj)
        end
    elseif data.startMillis then
        WNTaskMgr.nt_start_cd_m = data.startMillis
        WNTaskMgr.nt_start_cd_s = math.floor(data.startMillis/1000)
        if WNTaskMgr.lbl_cd then
            WNTaskMgr.ntCD:Show()
            WNTaskMgr.lbl_cd:SetTextStr(WNTaskMgr.nt_start_cd_s)
        end
    end
end

--国家诏令更新推送
function WNTaskMgr.PushEdict(data)
    local ui_root = MainUI.GetNationTask()
    local edict_root = wolf.UnitUIMgr:GetUINode(ui_root, "edict")
    edict_root:Show()
    local reqdata = data.reqList[1].target
    local rtstr = "<FRAME \"file\"=Data/Art/UI/icon_zc_item \"scale\"=0.8>zc_yuanbao</FRAME>"
    local nubstr = wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..data.serial)

    local contenet = nil
    local mubiao_str = nil
    if data.serial == data.serialCeil and data.completed then
        local donestr = wolf.TranslateMgr:GetInstance():GetText("world_title_qbwc")
        contenet = Utils.GenerateHtmlStr(
            {reqdata.requestName, "new_common2_18", 22}
        )
        mubiao_str = Utils.GenerateHtmlStr(
            {donestr, "new_common2_18", 22}
        )
    else
        contenet = Utils.GenerateHtmlStr(
            {reqdata.requestName, "new_common2_18", 22}
        )
        mubiao_str = Utils.GenerateHtmlStr(
            {"("..Utils.GetValueStr( reqdata.currVal ).."/"..Utils.GetValueStr( reqdata.needVal )..")", "new_common2_18", 22}
        )
    end

    Utils.DebugLog("WNTaskMgr",contenet)
    local rt = wolf.UnitUIMgr:GetUINode(edict_root, "rt")
    rt:SetTextStr(contenet)
    local mubiao = wolf.UnitUIMgr:GetUINode(edict_root, "mubiao")
    mubiao:SetTextStr(mubiao_str)
    edict_root:GetChildByName("btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if WGroupMgr.IsInCrs() then
            PageMgr.OpenMgr("KfgzTaskMgr",Common.Pack(KfgzTaskMgr.SHOW_TAB.EdictReward))
        elseif WGroupMgr.IsInEpt() then
            PageMgr.OpenMgr("KfyzTaskMgr",Common.Pack(KfyzTaskMgr.TAB_IDX.EDICT))
        else
            PageMgr.OpenMgr("NationTaskMgr",Common.Pack(NationTaskMgr.SHOW_TAB.EdictReward))
        end
    end)
    edict_root:GetChildByName("btn_click"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if WGroupMgr.IsInCrs() then
            PageMgr.OpenMgr("KfgzTaskMgr",Common.Pack(KfgzTaskMgr.SHOW_TAB.EdictReward))
        elseif WGroupMgr.IsInEpt() then
            PageMgr.OpenMgr("KfyzTaskMgr",Common.Pack(KfyzTaskMgr.TAB_IDX.EDICT))
        else
            PageMgr.OpenMgr("NationTaskMgr",Common.Pack(NationTaskMgr.SHOW_TAB.EdictReward))
        end
    end)
    WNTaskMgr.SetRedPointDatas("edict",data)

    local img_red = wolf.UnitUIMgr:GetUINode(edict_root, "img_red")
    if data.completed and data.state ~= 3 then
        img_red:Show()
    else
        img_red:Hide()
    end
end

--国家诏令更新推送
function WNTaskMgr.ReqEdict()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            WNTaskMgr.PushEdict(recv_data.data)
        end
    end
    if WGroupMgr.IsInCrs() then
        Network.Send_A("cross@nation@getEdictTask", {}, Recv)
    elseif WGroupMgr.IsInEpt() then
        Network.Send_A("yz@nation@getEdictTask", {}, Recv)
    elseif WGroupMgr.IsInCFT() then
        Network.Send_A("ovo@nation@getEdictTask", {}, Recv)
    else
        Network.Send_A("nation@getEdictTask", {}, Recv)
    end
end

--判断国家任务的状态    
function WNTaskMgr.GetNTaskState()
    return WNTaskMgr.is_carring or false
end

function WNTaskMgr.SetRedPointDatas(key, datas)
    WNTaskMgr.red_datas = WNTaskMgr.red_datas or {}
    local canReward = false
    if key == "task" then
        local task = nil

        --canReward 
        if datas.requestList then
            for i=1,#datas.requestList do
                task = datas.requestList[i]
                if task.canReward then
                    canReward = true
                    break
                end
            end
        else
            canReward = datas.canReward
        end
        
        WNTaskMgr.red_datas.task = canReward
    elseif key == "edict" then
        canReward = datas.completed and datas.state ~= 3
        WNTaskMgr.red_datas.edict = canReward
    end
end

function WNTaskMgr.GetRedPointDatas( )
    return WNTaskMgr.red_datas
end

-- 显示国家任务开始提示
function WNTaskMgr.ShowNTBeginTips(task_id, turn, callback)
    local pageName = PageMgr.GetCurPageName()
    if "WorldMgr" == pageName then
        WNTaskMgr.ntUICtrl:ShowNTBeginView(task_id, turn, nil, callback)
    end
end

-- 设置定时器
function WNTaskMgr.SetTimerUI(ui_timer, ui_timer_ex, leftMilsec, totalMilsec)
    ui_timer:Hide()
    ui_timer_ex:Hide()
    if leftMilsec < 60000 then
        ui_timer_ex:Show()
        ui_timer_ex:SetProgressTime(60)
        ui_timer_ex:SetMaxNum(60000)
        ui_timer_ex:SetCurNum(leftMilsec, true)
        ui_timer_ex:SetCurNum(0, false)
    else
        ui_timer:Show()
        ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        ui_timer:SetProgressTime(totalMilsec/1000)
        ui_timer:SetMaxNum(totalMilsec)
        ui_timer:SetCurNum(leftMilsec, true)
        ui_timer:SetCurNum(60000, false)
        WNTaskMgr.ui_time = ui_timer
        --
        local function RedTimer()
            ui_timer:Hide()
            ui_timer_ex:Show()
            ui_timer_ex:SetProgressTime(60)
            ui_timer_ex:SetMaxNum(60000)
            ui_timer_ex:SetCurNum(0, false)
            ui_timer_ex:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ()
                -- WNTaskMgr.is_carring = false
                -- MainUI.HideNationTasks()
            end)
        end
        ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, RedTimer)
    end
end

function WNTaskMgr.IsTJXRNationTask()
    return WNTaskMgr.task_id == WTag.TASK_TJXR
end

--国家界别列表
function WNTaskMgr.InitLevelList(levels)
    WNTaskMgr.levels = levels
end

--获取国家级别
function WNTaskMgr.GetNationLevel(forceId)
    if WNTaskMgr.levels == nil or forceId == 0 or forceId > 3 then 
        return 1 
    else
        return WNTaskMgr.levels[forceId] or 1
    end
end

----------------------------------del-------------------------------------

function WNTaskMgr.NationTaskPlayerStoneChange(data)
    local panel_nation = MainUI.GetPanelByKey("nation_task")

    if      WTag.TASK_GSCC == WNTaskMgr.task_id then
        --
    elseif  WTag.TASK_KJKT == WNTaskMgr.task_id then
        --
    elseif  WTag.TASK_MZRQ == WNTaskMgr.task_id then
        local ui_stone_normal = wolf.UnitUIMgr:GetUINode(
            panel_nation, "mzrq/stone/normal")
        --
        local ui_stone_btn = wolf.UnitUIMgr:GetUINode(ui_stone_normal, "btn")
        local ui_stone_btn_label = wolf.UnitUIMgr:GetUINode(ui_stone_normal, "btn/label")
        --
        ui_stone_btn:SetUIState(data["playerStone"]>0)
        --
        ui_stone_btn_label:SetTextStr(Utils.GenerateHtmlStr(
            {"world_task_mzrq_juanxian", "ui_btn_orange3", 20},
            {string.format("(%d)", data["playerStone"]), "ui_btn_orange_number", 20}
        ))
    end
end

function WNTaskMgr.NationTaskNationStoneChangecontent(data)
    local panel_nation = MainUI.GetPanelByKey("nation_task")

    if      WTag.TASK_GSCC == WNTaskMgr.task_id then
        --
    elseif  WTag.TASK_KJKT == WNTaskMgr.task_id then
        --
    elseif  WTag.TASK_MZRQ == WNTaskMgr.task_id then
        local ui_stone_normal = wolf.UnitUIMgr:GetUINode(
            panel_nation, "mzrq/stone/normal")
        --
        local ui_stone_num = wolf.UnitUIMgr:GetUINode(ui_stone_normal, "num_bg/label")
        local ui_stone_bar = wolf.UnitUIMgr:GetUINode(ui_stone_normal, "bar_bg/bar")
        --
        ui_stone_num:SetTextStr(
            wolf.TranslateMgr:GetInstance():GetText("world_task_mzrq_need_stone") .. 
            data["forceStone"] .. "/" .. WNTaskMgr.MZRQ_NEED_STONE)
        --
        ui_stone_bar:SetMaxNum(WNTaskMgr.MZRQ_NEED_STONE)
        ui_stone_bar:SetCurNum(data["forceStone"], true)
    end
end

function WNTaskMgr.NationTaskManCityChange(data)
    local panel_nation = MainUI.GetPanelByKey("nation_task")
    if      WTag.TASK_GSCC == WNTaskMgr.task_id then
        --
    elseif  WTag.TASK_KJKT == WNTaskMgr.task_id then
        --
    elseif  WTag.TASK_MZRQ == WNTaskMgr.task_id then
        local ui_btn_p = wolf.UnitUIMgr:GetUINode(
            panel_nation, "gscc/p_1/btn_p")
            ui_btn_p:Hide()
        if #data["cityIdSet"] > 0 then
            local idx = 0
            ui_btn_p:Show()
            local function MoveTo()
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(data["cityIdSet"][idx]), true)
                idx = idx + 1
                if idx > 3 then
                    idx = 1
                end
            end
            UIbtn.MakeBtn(ui_btn_p, "world_ui_weizhi", MoveTo)
        end
    end
end

function WNTaskMgr.IsTJXRNationTask()
    return WNTaskMgr.task_id == WTag.TASK_TJXR
end
----------------------------------del-------------------------------------
