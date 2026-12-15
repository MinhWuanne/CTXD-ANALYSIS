local BattleSimView = class("BattleSimView")

function BattleSimView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/battle_sim.layout")

    self.ui.btnWheel = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Btn_wheel")
    self.ui.btnSolo = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Btn_solo")
    self.ui.editBoxSoloTimes = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Image_solo_times_bg/EditBox_solo_times")
    self.ui.editBoxSoloTimes:SetText("5")
    self.ui.btnWatch = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Btn_watch")
    self.ui.cbxTick = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Cbx_tick")

    self.ui.btnWheel:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BattleSimMgr.StartWheel)
    self.ui.btnSolo:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        BattleSimMgr.StartSolo(tonumber(self.ui.editBoxSoloTimes:GetText()))
    end)
    self.ui.btnWatch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BattleSimMgr.WatchBattle)

    self.ui.lblWaitNumAtt = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Label_wheel_queue_att")
    self.ui.lblWaitNumDef = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Label_wheel_queue_def")
    self.ui.lblWinNumAtt = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Label_solo_win_att")
    self.ui.lblWinNumDef = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Label_solo_win_def")

    self.ui.inputReplay = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/EditBox_replay_id")
    if BattleScheduler.replayFileNameLatest then
        self.ui.inputReplay:SetText(BattleScheduler.replayFileNameLatest)
        BattleSimMgr.data.replayFile = BattleScheduler.replayFileNameLatest
    end
    self.ui.inputReplay:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End, function()
        BattleSimMgr.data.replayFile = self.ui.inputReplay:GetText()
    end)

    self.ui.btnBack = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Btn_back")
    self.ui.btnBack:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BattleMgr.Quit)

    self.pnlAdv = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_advanced/panel")

    self.pnlAdv.inputAptitude = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "aptitude")
    self.pnlAdv.inputBreak = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "break")
    self.pnlAdv.inputAwake = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "awake")

    self.pnlAdv.inputAttTreatureId = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "attTreatureId")
    self.pnlAdv.inputDefTreatureId = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "defTreatureId")
    self.pnlAdv.inputTreatureLv = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "treatureLv")

    self.pnlAdv.inputN = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "n")
    self.pnlAdv.inputM = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "m")

    self.pnlAdv.btnRandomParam = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "random")
    self.pnlAdv.btnRun = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "run")
    self.pnlAdv.btnRun:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        BattleSimMgr.RunAdv(
            tonumber(self.pnlAdv.inputAptitude:GetText()),
            tonumber(self.pnlAdv.inputBreak:GetText()),
            tonumber(self.pnlAdv.inputAwake:GetText()),

            tonumber(self.pnlAdv.inputAttTreatureId:GetText()),
            tonumber(self.pnlAdv.inputDefTreatureId:GetText()),
            tonumber(self.pnlAdv.inputTreatureLv:GetText()),

            tonumber(self.pnlAdv.inputN:GetText()),
            tonumber(self.pnlAdv.inputM:GetText()))
    end)

    self.pnlAdv.btnClose = wolf.UnitUIMgr:GetUINode(self.pnlAdv, "back")
    self.pnlAdv.btnClose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self.pnlAdv:Hide() end)

    self.ui.btnAdv = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_battle_sim/Btn_adv")
    self.ui.btnAdv:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self.pnlAdv:Show() end)
end

function BattleSimView:Dispose()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
    self.pnlAdv = nil
    self.ui = nil
end

function BattleSimView:IsTick()
    return 1 == self.ui.cbxTick:GetStatus()
end

function BattleSimView:UpdateWaitNum(side)
    local lbl = nil
    if BattleConstants.Side.ATT == side then
        lbl = self.ui.lblWaitNumAtt
    elseif BattleConstants.Side.DEF == side then
        lbl = self.ui.lblWaitNumDef
    end
    lbl:SetTextStr(tostring(BattleSimMgr.data.sidesInfo[side].waitNum))
end

function BattleSimView:UpdateWinNum(side)
    local lbl = nil
    if BattleConstants.Side.ATT == side then
        lbl = self.ui.lblWinNumAtt
    elseif BattleConstants.Side.DEF == side then
        lbl = self.ui.lblWinNumDef
    end
    lbl:SetTextStr(tostring(BattleSimMgr.data.sidesInfo[side].winNum))
end

function BattleSimView:Show()
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    wolf.UnitUIMgr:GetInstance():ToTop(self.ui)
end

function BattleSimView:Hide()
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
end

return BattleSimView