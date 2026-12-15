local TextNodeCombo = class("TextNodeCombo", BattleCls.CTextNode)

function TextNodeCombo:Init()
    BattleCls.CTextNode.Init(self, "battle_text_combo")

    self.bg = wolf.UnitUIMgr:GetUINode(self.node, "Image_bg")
    self.bg:Hide()
end

function TextNodeCombo:Show(pos, comboNum, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "Label_combo_num")
    lbl:SetTextStr(tostring(comboNum))

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

function TextNodeCombo:Animate_()
    self.bg:PlayShow()

    local scale = 1.6
    self.node:SetLocalScale(scale)

    local zoom = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.1), 1)
    local delay = wolf.DoDelayTime:Create(BattleHelper.GetDoActionDuration(0.8))
    local fadeOut = wolf.DoFadeOut:Create(BattleHelper.GetDoActionDuration(0.4))

    local sequence = wolf.DoSequence:Create(zoom, delay, fadeOut)
    sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, function() self:OnAnimationFinished_() end)
    self.node:RunAction(sequence)
end

function TextNodeCombo:Reset_()
    self.bg:Hide()

    BattleCls.CTextNode.Reset_(self)
end

return TextNodeCombo