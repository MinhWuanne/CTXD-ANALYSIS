local TextNodeHurtExtraDamage = class("TextNodeHurtExtraDamage", BattleCls.CTextNode)

function TextNodeHurtExtraDamage:Init()
    BattleCls.CTextNode.Init(self, "battle_text_hurt_extra_damage")
end

function TextNodeHurtExtraDamage:Show(pos, extraDamage, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr("-" .. tostring(extraDamage))

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeHurtExtraDamage