local WorldBattleResultUI = class("WorldBattleResultUI")

function WorldBattleResultUI:ctor()

end

function WorldBattleResultUI:Start(resultData, callback)
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_battle_result.layout")
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_world_battle/panel")
    self.btnClose = wolf.UnitUIMgr:GetUINode(self.layout, "layout_btn/btn")
    self.btnClose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.CloseView()
        if nil ~= callback then callback() end
    end)

    self.panel_info = wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")

    self.ui.lblResult = wolf.UnitUIMgr:GetUINode(self.ui, "RichText_result")
    self.ui.lblResultWin = wolf.UnitUIMgr:GetUINode(self.ui, "RichText_result_win")
    self.ui.lblCityName = wolf.UnitUIMgr:GetUINode(self.ui, "img_name_bg/Label_city_name")
    self.ui.containerTerrain = wolf.UnitUIMgr:GetUINode(self.ui, "Container_terrain")
    self.ui.containerForce = wolf.UnitUIMgr:GetUINode(self.ui, "Container_force")

    self.resultData = resultData
    self:UpdateKillInfo( self.resultData.killDataCount )
    local forceName
    if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
        BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
    then
        forceName = WXgghMgr.GetForceName(resultData["areaForce"])
    else
        forceName = Utils.GetAliasByForceId(resultData["areaForce"])
    end

    if 1 == resultData["battleResult"] then
        if PlayerData.force == resultData["areaForce"] then
            self.ui.lblResultWin:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("world_battle_result_1"),
                "new_" .. Utils.GetAreaType(resultData["areaForce"]) .. "3",
                wolf.TranslateMgr:GetInstance():GetText(forceName),
                wolf.TranslateMgr:GetInstance():GetText(CfgMgr.GetWorldCityById(resultData["areaId"]).name)))
--            self.ui.win:Show()
        else
            self.ui.lblResult:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("world_battle_result_3"),
                "new_" .. Utils.GetAreaType(resultData["areaForce"]) .. "3",
                wolf.TranslateMgr:GetInstance():GetText(forceName),
                wolf.TranslateMgr:GetInstance():GetText(CfgMgr.GetWorldCityById(resultData["areaId"]).name)))
--            self.ui.win:Hide()
        end
    else
        if PlayerData.force == resultData["areaForce"] then
            self.ui.lblResultWin:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("world_battle_result_2"),
                "new_" .. Utils.GetAreaType(resultData["areaForce"]) .. "3",
                wolf.TranslateMgr:GetInstance():GetText(forceName),
                wolf.TranslateMgr:GetInstance():GetText(CfgMgr.GetWorldCityById(resultData["areaId"]).name)))
--            self.ui.win:Show()
        else
            self.ui.lblResult:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("world_battle_result_4"),
                "new_" .. Utils.GetAreaType(resultData["areaForce"]) .. "3",
                wolf.TranslateMgr:GetInstance():GetText(forceName),
                wolf.TranslateMgr:GetInstance():GetText(CfgMgr.GetWorldCityById(resultData["areaId"]).name)))
--            self.ui.win:Hide()
        end
    end

    self.ui.lblCityName:SetTextStr(CfgMgr.GetWorldCityById(resultData["areaId"]).name)
    self.ui.containerTerrain:SetIndex(CfgMgr.GetWorldCityById(resultData["areaId"]).terrain - 1)

    self.ui.containerForce:SetIndex(resultData["areaForce"] - 1)
    self.ui.containerForce:Hide()
    local delay = wolf.DoDelayTime:Create(1)
    delay:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        self.ui.containerForce:PlayShow()
    end)
    self.ui.containerForce:RunAction(delay)
end

function WorldBattleResultUI:UpdateKillInfo( info )
    local kill = info["kill"..PlayerData.force] or 0
    local harm = info["harm"..PlayerData.force] or 0

    if 0 == kill and 0 == harm then
        self.panel_info:Hide()
        return
    end

    local rich1 = wolf.UnitUIMgr:GetUINode(self.panel_info, "rich1")
    local str = string.format(Utils.GetString("battle_des_1"),tostring(harm))
    rich1:SetTextStr(str)

    local rich1 = wolf.UnitUIMgr:GetUINode(self.panel_info, "rich2")
    local str = string.format(Utils.GetString("battle_des_2"),tostring(kill))
    rich1:SetTextStr(str)

    local rich1 = wolf.UnitUIMgr:GetUINode(self.panel_info, "rich3")
    rich1:SetTextStr("battle_des_3")

    self.panel_info:Show()
end

function WorldBattleResultUI:Over()
    self.resultData = nil

    self.ui.containerForce:RemoveAllAction()

    self.ui = nil
    self.btnClose = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
    self.layout = nil
end

return WorldBattleResultUI