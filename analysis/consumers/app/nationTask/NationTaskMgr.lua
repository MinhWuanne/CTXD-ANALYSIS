--国家任务,召令
NationTaskMgr = tableEx("NationTaskMgr", NationTaskMgr)

NationTaskMgr.SHOW_TAB = {
    NationTask = 0,
    EdictReward = 1,
    RankReward = 2
}

function NationTaskMgr.Init()
end

function NationTaskMgr.Free()
end

function NationTaskMgr.Alloc()
    NationTaskMgr.layout  = nil
    NationTaskMgr.ui_root = nil
    NationTaskMgr.ntView  = nil

    NationTaskMgr.tabIdx   = 0
    NationTaskMgr.tablist  = {}
    NationTaskMgr.viewlist = {}
end

function NationTaskMgr.Start(tab_idx)
    NationTaskMgr.Alloc()
    --
    NationTaskUIMgr.LockEndUI()
    NationTaskMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/wnation.layout")
    NationTaskMgr.ui_root = wolf.UnitUIMgr:GetUINode(NationTaskMgr.layout, "RootView/root")
    --
    NationTaskMgr.ShowNationTaskView(tab_idx)

end

function NationTaskMgr.Over()
    if NationTaskMgr.ntView then
        NationTaskMgr.ntView:Over()
    end
    if NationTaskMgr.layout then
        wolf.UnitUIMgr:GetInstance():RemoveUI(NationTaskMgr.layout)
    end
    NationTaskMgr.Alloc()
    NationTaskUIMgr.UnlockEndUI()
end

-- 获取国家任务信息
function NationTaskMgr.GetNationTaskInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data, recv_data.state)
            end
        end
    end
    local request = "getNationTaskInfo"
    if WGroupMgr.IsInCFT() then
        request = "ovo@"..request
    end
    Network.Send_A(request, {}, Recv)
end
-- 获取国家诏令奖励信息
function NationTaskMgr.GetNationEdictInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data)
            end
        end
    end
    local request = "nation@getEdictTask"
    if WGroupMgr.IsInCFT() then
        request = "ovo@"..request
    end
    Network.Send_A(request, {}, Recv)
end

function NationTaskMgr.ShowNationTaskView(tab_idx)
    NationTaskMgr.ntView = require("src.app.nationTask.view.NationTaskView").new(NationTaskMgr.ui_root)
    NationTaskMgr.ntView:Start(tab_idx)
    UITitle.SetTitle("NationTaskMgr", "wnation.layout", 0, "title_guojiarenwu")
end

--国家诏令更新推送
function NationTaskMgr.PushEdict(data)
    if NationTaskMgr.ntView then
        NationTaskMgr.ntView:UpdateEdictView(data)
    end
end
