local TextNodeRecover = class("TextNodeRecover", BattleCls.CTextNode)

function TextNodeRecover:Init()
    BattleCls.CTextNode.Init(self, "battle_text_recover")
end

function TextNodeRecover:Show(pos, recover, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr("+" .. tostring(recover))

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeRecover