local TextNodeSoloResult = class("TextNodeSoloResult", BattleCls.CTextNode)

function TextNodeSoloResult:Init()
    BattleCls.CTextNode.Init(self, "battle_text_solo_result")
end

function TextNodeSoloResult:Show(pos, win, layerLevel, owner, callback)
    if true == win then
        self.node:SetTextStr("battle_solo_win")
    else
        self.node:SetTextStr("battle_solo_lose")
    end

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeSoloResult