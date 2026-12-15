KfyzTaskMgr = tableEx("KfyzTaskMgr", KfyzTaskMgr)

KfyzTaskMgr.TAB_IDX = {
    TASK = 0,
    EDICT = 1,
    RANK = 2
}

function KfyzTaskMgr.Init()
end

function KfyzTaskMgr.Free()
end

function KfyzTaskMgr.Alloc()
	KfyzTaskMgr.layout = nil
	KfyzTaskMgr.ui_root = nil
	KfyzTaskMgr.view = nil
	--
	KfyzTaskMgr.yzInfoCtrl = nil
end

function KfyzTaskMgr.Start(tab_idx)
	KfyzTaskMgr.Alloc()
	KfyzTaskMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kfyzResult.layout")
	KfyzTaskMgr.ui_root = wolf.UnitUIMgr:GetUINode(KfyzTaskMgr.layout, "layout/root")
	--
    KfyzTaskMgr.yzInfoCtrl = require("src.app.kfyzTask.ctrl.KfyzTaskInfoCtrl").new()
    KfyzTaskMgr.yzInfoCtrl:Start()
    --
    KfyzTaskMgr.ShowKfyzResultView(tab_idx)
end

function KfyzTaskMgr.Over()
	KfyzTaskMgr.yzInfoCtrl:Over()
	KfyzTaskMgr.view:Over()
	wolf.UnitUIMgr:GetInstance():RemoveUI(KfyzTaskMgr.layout)
	KfyzTaskMgr.Alloc()
end

function KfyzTaskMgr.ShowKfyzResultView(tab_idx)
	KfyzTaskMgr.view = require("src.app.kfyzTask.view.KfyzResultView").new(KfyzTaskMgr.ui_root)
	KfyzTaskMgr.view:Start(tab_idx)
    UITitle.SetTitle("KfyzTaskMgr", "kfyzResult.layout", 1, "title_Kuafuyuanzheng")
end

--------------------------------------------

function KfyzTaskMgr.GetNationTaskReward(id, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(recv_data.data.rewards)
            if callback then
                callback()
            end
        else
        end
	end	
	Network.Send_A("yz@getNationTaskReward", {target = id}, Recv)
end