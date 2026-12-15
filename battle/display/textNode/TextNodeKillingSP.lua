local TextNodeKillingSP = class("TextNodeKillingSP", BattleCls.CTextNode)

function TextNodeKillingSP:Init()
    BattleCls.CTextNode.Init(self, "battle_text_killing_sp")
end

function TextNodeKillingSP:Show(pos, spAdded, layerLevel, owner, callback)
    local fmt = wolf.TranslateMgr:GetInstance():GetText("battle_killing_sp")
    local text = string.format(fmt, spAdded or 0)
    local target = nil
    local childNum = self.node.GetChildNum and self.node:GetChildNum() or 0
    for i = 0, childNum - 1 do
        local ch = self.node:GetControlByIndex(i)
        if ch and ch:GetNodeName() == "label" then
            local cur = ch.GetTextStr and ch:GetTextStr() or ""
            if string.find(cur, "%%d") or cur == "battle_killing_sp" then
                target = ch
                break
            end
            target = ch
        end
    end
    if not target then
        target = wolf.UnitUIMgr:GetUINode(self.node, "label")
    end
    if target then
        target:SetTextStr(text)
    end

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeKillingSP