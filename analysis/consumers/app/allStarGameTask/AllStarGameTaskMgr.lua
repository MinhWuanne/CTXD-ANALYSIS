AllStarGameTaskMgr = tableEx("AllStarGameTaskMgr", AllStarGameTaskMgr)

AllStarGameTaskMgr.SHOW_TAB = {
    NationTask = 0,
    EdictReward = 1,
    RankReward = 2
}

function AllStarGameTaskMgr.Init()
end

function AllStarGameTaskMgr.Free()
end

function AllStarGameTaskMgr.Alloc()
    AllStarGameTaskMgr.layout  = nil
    AllStarGameTaskMgr.ui_root = nil
    AllStarGameTaskMgr.panel_intro = nil
    AllStarGameTaskMgr.taskView  = nil
end

function AllStarGameTaskMgr.Start(tab_idx)
    AllStarGameTaskMgr.Alloc()
    --
    AllStarGameTaskMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/all_star_game_task.layout")
    AllStarGameTaskMgr.ui_root = wolf.UnitUIMgr:GetUINode(AllStarGameTaskMgr.layout, "panel_enter/root")
    AllStarGameTaskMgr.panel_intro = wolf.UnitUIMgr:GetUINode(AllStarGameTaskMgr.layout, "rule_intro/panel_intro")
    -- --
    AllStarGameTaskMgr.ShowAllStarGameTaskView(tab_idx)
end

function AllStarGameTaskMgr.Over()
    if AllStarGameTaskMgr.taskView then
        AllStarGameTaskMgr.taskView:Over()
    end
    if AllStarGameTaskMgr.layout then
        wolf.UnitUIMgr:GetInstance():RemoveUI(AllStarGameTaskMgr.layout)
    end
    AllStarGameTaskMgr.Alloc()
end

function AllStarGameTaskMgr.ShowAllStarGameTaskView(tab_idx)
	AllStarGameTaskMgr.taskView = require("src.app.allStarGameTask.view.AllStarGameTaskView").new(AllStarGameTaskMgr.ui_root)
	AllStarGameTaskMgr.taskView:Start(tab_idx)
    UITitle.SetTitle("AllStarGameTaskMgr", "all_star_game_task.layout", 1, "all_star_game")
end