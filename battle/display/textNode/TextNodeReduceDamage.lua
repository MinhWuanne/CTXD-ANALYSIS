local TextNodeReduceDamage = class("TextNodeReduceDamage", BattleCls.CTextNode)

function TextNodeReduceDamage:Init()
    BattleCls.CTextNode.Init(self, "battle_text_reduce_damage")
end

function TextNodeReduceDamage:Show(pos, extraDamage, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr(tostring(extraDamage))

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeReduceDamage