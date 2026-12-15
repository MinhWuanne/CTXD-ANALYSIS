NationTaskUIMgr = {}

-- 国家任务状态
NationTaskUIMgr.STATE = {
    NONE  = 0,
    BEGAN = 1,
    DOING = 2,
    OVER  = 3,
}

local function Log(tag)
    print(string.format("--------------NationTaskUIMgr.%s + stl--------------", tag))
    print(NationTaskUIMgr.preTurn)
    print(NationTaskUIMgr.curTurn)
    print(string.format("--------------NationTaskUIMgr.%s + end--------------", tag))
end

function NationTaskUIMgr.Init()
    NationTaskUIMgr.taskBegin = true
    NationTaskUIMgr.preTurn   = nil
    NationTaskUIMgr.curTurn   = nil
    -- Log("Init")
end

function NationTaskUIMgr.Free()
    NationTaskUIMgr.taskBegin = true
    NationTaskUIMgr.preTurn   = nil
    NationTaskUIMgr.curTurn   = nil
    -- Log("Free")
end

function NationTaskUIMgr.Alloc()
	NationTaskUIMgr.taskId  	  = nil
	NationTaskUIMgr.taskState	  = nil
    NationTaskUIMgr.nt_start_cd_m = 0 -- 国家任务开始倒计时
    NationTaskUIMgr.nt_start_cd_s = 0
    NationTaskUIMgr.sound_cd      = 0  -- 国家任务结束3分钟倒计时
    --
    NationTaskUIMgr.ui_begin      = nil
    NationTaskUIMgr.ui_sdz_chn    = nil
    NationTaskUIMgr.ui_begin_cd   = nil
end

function NationTaskUIMgr.Start()
	NationTaskUIMgr.Alloc()
    --
    -- Log("Start")
    --
    AppUser.AddUpdate("NationTaskUIMgr", NationTaskUIMgr.Update)
    AppUser.AddPush("push@nationTaskChange", "NationTaskUIMgr", NationTaskUIMgr.NationTaskChange)
    AppUser.AddPush("push@nationTask", "NationTaskUIMgr", NationTaskUIMgr.NationSDZTaskChange)
    --
    AppUser.AddPush("cross@push@nationTaskChange", "NationTaskUIMgr", NationTaskUIMgr.NationTaskChange)
    AppUser.AddPush("cross@push@nationTask", "NationTaskUIMgr", NationTaskUIMgr.NationSDZTaskChange)
    --
    AppUser.AddPush("yz@push@nationTaskChange", "NationTaskUIMgr", NationTaskUIMgr.NationTaskChange)
    AppUser.AddPush("yz@push@nationTask", "NationTaskUIMgr", NationTaskUIMgr.KfyzBeginCD)

    --
    AppUser.AddPush("qmx@push@nationTaskChange", "NationTaskUIMgr", NationTaskUIMgr.NationTaskChange)
    AppUser.AddPush("qmx@push@nationTask", "NationTaskUIMgr", NationTaskUIMgr.NationSDZTaskChange)
end

function NationTaskUIMgr.Over()
    if NationTaskUIMgr.ui_begin then
        NationTaskUIMgr.ui_begin:Over()
    end
    if NationTaskUIMgr.ui_sdz_chn then
        NationTaskUIMgr.ui_sdz_chn:Over()
    end
    if NationTaskUIMgr.ui_begin_cd then
        NationTaskUIMgr.ui_begin_cd:Over()
    end
    -- Log("Over")
    --
    AppUser.RemoveUpdate("NationTaskUIMgr")
    AppUser.RemovePush("push@nationTaskChange", "NationTaskUIMgr")
    AppUser.RemovePush("push@nationTask", "NationTaskUIMgr")
    --
	NationTaskUIMgr.Alloc()
end

function NationTaskUIMgr.TaskOver()
    if NationTaskUIMgr.ui_begin then
        NationTaskUIMgr.ui_begin:Over()
        NationTaskUIMgr.ui_begin = nil
    end
    if NationTaskUIMgr.ui_sdz_chn then
        NationTaskUIMgr.ui_sdz_chn:Over()
        NationTaskUIMgr.ui_sdz_chn = nil
    end
    if NationTaskUIMgr.ui_begin_cd then
        NationTaskUIMgr.ui_begin_cd:Over()
        NationTaskUIMgr.ui_begin_cd = nil
    end
end

function NationTaskUIMgr.Update(_delta)
    NationTaskUIMgr.SwitchNTSoundCD(_delta)
end

function NationTaskUIMgr.SetNTCurTurn(turn)
    NationTaskUIMgr.curTurn = turn
end

function NationTaskUIMgr.NationTaskChange(pushData)
    local data = pushData.data
	NationTaskUIMgr.taskId = data.taskId
    local taskInfo = data["taskData"..NationTaskUIMgr.taskId]
    NationTaskUIMgr.taskState = taskInfo.taskState
    --
    NationTaskUIMgr.playSound = false
    if data.taskId == WTag.TASK_SDGS then
        if taskInfo.turns then
            NationTaskUIMgr.preTurn = NationTaskUIMgr.curTurn
            NationTaskUIMgr.curTurn = taskInfo.turns[1].turn
        end
    else
        NationTaskUIMgr.preTurn = NationTaskUIMgr.curTurn
        NationTaskUIMgr.curTurn = taskInfo.turn
    end
    --
    NationTaskUIMgr.sound_cd = nil
    if WTag.TASK_SDGS == data["taskId"] then
        NationTaskUIMgr.sound_cd = taskInfo.turns and taskInfo.turns[#taskInfo.turns].leftMilsec or 0
    else
        NationTaskUIMgr.sound_cd = taskInfo.leftMilsec or 0
    end
    --
    NationTaskUIMgr.ShowNTTips(data)
end

function NationTaskUIMgr.NationSDZTaskChange(pushData)
    local data = pushData.data
    if data.quickObj then
        NationTaskUIMgr.ShowSDZChnView(data.quickObj)
    elseif data.startMillis then
        NationTaskUIMgr.ShowNTBeginCDView(math.floor(data.startMillis/1000))
    end
end

function NationTaskUIMgr.KfyzBeginCD(pushData)
    local data = pushData.data
    if data.startMillis then
        TipsMgr.ShowKfyzCD(math.floor(data.startMillis/1000), "kfyz_task_info_5")
    end
end

function NationTaskUIMgr.ShowNTTips(data)
    local taskInfo = data["taskData"..NationTaskUIMgr.taskId]
    if NationTaskUIMgr.STATE.DOING == NationTaskUIMgr.taskState then
        if NationTaskUIMgr.CheckNTBegin() then
            WorldMgr.CheckMusic()
            --
            NationTaskUIMgr.ShowNTBeginTips(NationTaskUIMgr.taskId, NationTaskUIMgr.curTurn)
            MainUI.SetTokenVisible(true)
        else
            if NationTaskUIMgr.taskId ~= WTag.TASK_SDGS and NationTaskUIMgr.preTurn and NationTaskUIMgr.curTurn > NationTaskUIMgr.preTurn then
                NationTaskUIMgr.ShowNTBeginTips(NationTaskUIMgr.taskId, NationTaskUIMgr.curTurn)
            end
        end
    elseif taskInfo.result then
        NationTaskUIMgr.TaskOver()
        NationTaskUIMgr.ShowNTEndTips(data)
        NationTaskUIMgr.playSound = false
        NationTaskUIMgr.perTurn   = nil
        NationTaskUIMgr.curTurn   = nil
    end
end

-- 显示国家任务开始提示
function NationTaskUIMgr.ShowNTBeginTips(task_id, turn, callback)
    local pageName = PageMgr.GetCurPageName()
    if "WorldMgr" == pageName or "CrossMgr" == pageName or "EptMgr" == pageName or "CFTMgr" == pageName or "QMXMgr" == pageName then
        NationTaskUIMgr.ShowNTBeginView(task_id, turn, nil, callback)
    end
end

-- 显示国家任务结束提示
function NationTaskUIMgr.ShowNTEndTips(data)
    local pageName = PageMgr.GetCurPageName()
    if "WorldMgr" == pageName or "CrossMgr" == pageName or "EptMgr" == pageName or "CFTMgr" == pageName or "QMXMgr" == pageName then
        NationTaskUIMgr.ShowNTBeginView(nil, nil, "nation_task_end", function()
            if "WorldMgr" == PageMgr.GetCurPageName() or "CrossMgr" == PageMgr.GetCurPageName() or "EptMgr" == pageName or "CFTMgr" == pageName or "QMXMgr" == pageName then
                NationTaskUIMgr.ShowNTEndView(data)
            end
        end)
    end
end

--  国家任务每轮结束3分钟前音乐切换
function NationTaskUIMgr.SwitchNTSoundCD(_delta)
    if NationTaskUIMgr.CheckNTSoundCD() and false == NationTaskUIMgr.playSound then
        WorldMgr.CheckMusic()
        NationTaskUIMgr.playSound = true
    else
        if NationTaskUIMgr.sound_cd then
            NationTaskUIMgr.sound_cd = NationTaskUIMgr.sound_cd - _delta*1000
        end
    end
end

function NationTaskUIMgr.CheckNTBegin()
    return 1 == NationTaskUIMgr.curTurn and not NationTaskUIMgr.preTurn
end

function NationTaskUIMgr.CheckNTSoundCD()
    return NationTaskUIMgr.sound_cd and 0 < NationTaskUIMgr.sound_cd and NationTaskUIMgr.sound_cd <= 3*60*1000
end

---------------------------------

function NationTaskUIMgr.ShowNTBeginCDView(cd, callback)
    --
    TipsMgr.ShowMsgCD(cd, nil, callback)
end

function NationTaskUIMgr.ShowNTBeginView(task_id, turn, text, callback)
    if not NationTaskUIMgr.ui_begin then
        NationTaskUIMgr.ui_begin = require("src.app.nationTaskUI.view.NationTaskBegin").new()
    end
    NationTaskUIMgr.ui_begin:Start(task_id, turn, text, callback)
end

function NationTaskUIMgr.ShowSDZChnView(data, callback)
    if not NationTaskUIMgr.ui_sdz_chn then
        NationTaskUIMgr.ui_sdz_chn = require("src.app.nationTaskUI.view.NationTaskSDZChn").new()
    end
    NationTaskUIMgr.ui_sdz_chn:Start(data, callback)
end

function NationTaskUIMgr.ShowNTEndView(data)
    if NationTaskUIMgr.lock then
        return
    end
    PageMgr.OpenView("src.app.nationTaskUI.view.NationTaskEnd", Common.Pack(data),{true})
end

function NationTaskUIMgr.LockEndUI()
    NationTaskUIMgr.lock = true
end

function NationTaskUIMgr.UnlockEndUI()
    NationTaskUIMgr.lock = false
end
