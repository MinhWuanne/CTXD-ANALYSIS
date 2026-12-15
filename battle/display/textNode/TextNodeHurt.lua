local TextNodeHurt = class("TextNodeHurt", BattleCls.CTextNode)

function TextNodeHurt:Init()
    BattleCls.CTextNode.Init(self, "battle_text_hurt")
end

function TextNodeHurt:Show(pos, damage, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr("-" .. tostring(damage))

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeHurt