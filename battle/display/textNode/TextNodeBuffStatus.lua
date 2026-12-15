local TextNodeBuffStatus = class("TextNodeBuffStatus", BattleCls.CTextNode)

function TextNodeBuffStatus:Init()
    BattleCls.CTextNode.Init(self, "battle_text_buff_status")
end

function TextNodeBuffStatus:Show(pos, statusType, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr(BuffEffectTable.buff[statusType].name)

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeBuffStatus