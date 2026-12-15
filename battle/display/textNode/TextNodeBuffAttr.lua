local TextNodeBuffAttr = class("TextNodeBuffAttr", BattleCls.CTextNode)

function TextNodeBuffAttr:Init()
    BattleCls.CTextNode.Init(self, "battle_text_buff_attr")
    
    self.icon = wolf.UnitUIMgr:GetUINode(self.node, "icon")
    self.label = wolf.UnitUIMgr:GetUINode(self.node, "label")
end

function TextNodeBuffAttr:Show(pos, attrType, layerLevel, owner, callback)
    local icon = wolf.UnitUIMgr:GetUINode(self.node, "icon")
    local label = wolf.UnitUIMgr:GetUINode(self.node, "label")
    local arrow = wolf.UnitUIMgr:GetUINode(self.node, "arrow")

    icon:SetImageInfo(BuffEffectTable.buff[attrType].icon or "")
    label = wolf.UnitUIMgr:GetUINode(self.node, "label")
    if "Incr" == string.sub(attrType, -4) then
        label:SetTextTemplate("new_zhandou_shuxing1")
        arrow:SetIndex(0)
    else
        label:SetTextTemplate("new_zhandou_shuxing2")
        arrow:SetIndex(1)
    end
    label:SetTextStr(BuffEffectTable.buff[attrType].name)

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeBuffAttr