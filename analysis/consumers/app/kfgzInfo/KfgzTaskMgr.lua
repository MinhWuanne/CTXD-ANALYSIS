KfgzTaskMgr = tableEx("KfgzTaskMgr", KfgzTaskMgr)

KfgzTaskMgr.SHOW_TAB = {
    NationTask = 0,
    EdictReward = 1,
    RankReward = 2
}

function KfgzTaskMgr.Init()
end

function KfgzTaskMgr.Free()
end

function KfgzTaskMgr.Alloc()
    KfgzTaskMgr.layout  = nil
    KfgzTaskMgr.ui_root = nil
    KfgzTaskMgr.panel_intro = nil
    KfgzTaskMgr.kfgzView  = nil
end

function KfgzTaskMgr.Start(tab_idx)
    KfgzTaskMgr.Alloc()
    --
    KfgzTaskMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/kfgz_info.layout")
    KfgzTaskMgr.ui_root = wolf.UnitUIMgr:GetUINode(KfgzTaskMgr.layout, "kfgz/root")
    KfgzTaskMgr.panel_intro = wolf.UnitUIMgr:GetUINode(KfgzTaskMgr.layout, "rule_intro/panel_intro")
    -- --
    KfgzTaskMgr.ShowKfgzTaskView(tab_idx)
end

function KfgzTaskMgr.Over()
    if KfgzTaskMgr.kfgzView then
        KfgzTaskMgr.kfgzView:Over()
    end
    if KfgzTaskMgr.layout then
        wolf.UnitUIMgr:GetInstance():RemoveUI(KfgzTaskMgr.layout)
    end
    KfgzTaskMgr.Alloc()
end

function KfgzTaskMgr.ShowKfgzTaskView(tab_idx)
	KfgzTaskMgr.kfgzView = require("src.app.kfgzInfo.view.KfgzTaskView").new(KfgzTaskMgr.ui_root)
	KfgzTaskMgr.kfgzView:Start(tab_idx)
    UITitle.SetTitle("KfgzTaskMgr", "kfgz_info.layout", 1, "title_Kuafuguozhan")
end