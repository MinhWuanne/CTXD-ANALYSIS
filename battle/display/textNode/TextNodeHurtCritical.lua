local TextNodeHurtCritical = class("TextNodeHurtCritical", BattleCls.CTextNode)

function TextNodeHurtCritical:Init()
    BattleCls.CTextNode.Init(self, "battle_text_hurt_critical")

    self.bg = wolf.UnitUIMgr:GetUINode(self.node, "Image_bg")
    self.bg:Hide()
end

function TextNodeHurtCritical:Show(pos, damage, crit, double, layerLevel, owner, callback)
    local lblType = wolf.UnitUIMgr:GetUINode(self.node, "Label_hurt_type")
    local lblDamage = wolf.UnitUIMgr:GetUINode(self.node, "Label_hurt_hp")

    if crit and not double then
        lblType:SetTextStr("battle_hurt_crit")
    elseif double and not crit then
        lblType:SetTextStr("battle_hurt_double")
    elseif crit and double then
        lblType:SetTextStr("battle_hurt_crit_double")
    end

    lblDamage:SetTextStr("-" .. tostring(damage))

    BattleCls.CTextNode.Show(self, cc.pAdd(pos, cc.p(math.random(-5, 5), math.random(-5, 5))), layerLevel, owner, callback)
end

function TextNodeHurtCritical:Animate_()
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

function TextNodeHurtCritical:Reset_()
    self.bg:Hide()

    BattleCls.CTextNode.Reset_(self)
end

return TextNodeHurtCritical