local GroundSidesMarkUI = class("GroundSidesMarkUI", BattleCls.CBattlefieldDisplay)

function GroundSidesMarkUI:Init()
    if BattleScheduler.battle:IsMacro() then
--        self.ui = wolf.UnitUIMgr:CreateUITemplate("battle_macro_groud_mark")
        error()
    else
        self.ui = wolf.UnitUIMgr:CreateUITemplate("battle_groud_sides_mark")
    end
    self.ui:NotReleaseByParent()
    self.ui:SetCreateRenderLayer(true)

    BattleCls.CBattlefieldDisplay.Init(self, self.ui)

    self.ui.lblAtt = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_texts/Label_att")
    self.ui.lblDef = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_texts/Label_def")
    self.ui.lblOffensiveAtt = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_texts/Image_offensive_att")
    self.ui.lblOffensiveDef = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_texts/Image_offensive_def")

    self:UpdateUI()
end

function GroundSidesMarkUI:Dispose()
    self.ui.lblAtt = nil
    self.ui.lblDef = nil

    self.ui:LeaveParent()
    self.ui = nil

    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function GroundSidesMarkUI:UpdateUI()
    if nil ~= next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops) then
        if BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].uniqueId == PlayerData.uniqueId then
            self.ui.lblAtt:SetTextStr("battle_ground_mark_my_side")
            self.ui.lblAtt:SetTextTemplate("new_chengchi_caozuo1")
        else
            self.ui.lblAtt:SetTextStr("battle_ground_mark_other_side")
            self.ui.lblAtt:SetTextTemplate("new_chengchi_caozuo2")
        end
    else
        self.ui.lblAtt:SetTextStr("")
    end

    if nil ~= next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops) then
        if BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].uniqueId == PlayerData.uniqueId then
            self.ui.lblDef:SetTextStr("battle_ground_mark_my_side")
            self.ui.lblDef:SetTextTemplate("new_chengchi_caozuo1")
        else
            self.ui.lblDef:SetTextStr("battle_ground_mark_other_side")
            self.ui.lblDef:SetTextTemplate("new_chengchi_caozuo2")
        end
    else
        self.ui.lblDef:SetTextStr("")
    end

    if  nil ~= next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops) and
        nil ~= next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops)
    then
        if BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].fightPower >= BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].fightPower then
            self.ui.lblOffensiveAtt:Show()
            self.ui.lblOffensiveDef:Hide()
        else
            self.ui.lblOffensiveAtt:Hide()
            self.ui.lblOffensiveDef:Show()
        end
    else
        self.ui.lblOffensiveAtt:Hide()
        self.ui.lblOffensiveDef:Hide()
    end
end

function GroundSidesMarkUI:Hide(callback)
    self:FadeOut(0.5, callback)
end

return GroundSidesMarkUI
