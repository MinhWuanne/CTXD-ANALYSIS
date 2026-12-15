local TextNodeAbsorb = class("TextNodeAbsorb", BattleCls.CTextNode)

function TextNodeAbsorb:Init()
    BattleCls.CTextNode.Init(self, "battle_text_absorb")
end

function TextNodeAbsorb:Show(pos, extraDamage, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr(tostring(extraDamage))

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeAbsorb