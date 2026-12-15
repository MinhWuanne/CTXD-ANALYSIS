local TextNodeLabel = class("TextNodeLabel", BattleCls.CTextNode)

function TextNodeLabel:Init()
    BattleCls.CTextNode.Init(self, "battle_text_label")
end

function TextNodeLabel:Show(pos, text, template, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")

    lbl:SetTextTemplate(template)
    lbl:SetTextStr(text)

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeLabel