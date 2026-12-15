local PlayerZhiHuoXi = class("PlayerZhiHuoXi", BattleCls.CPlayerCommonSkill)

function PlayerZhiHuoXi:OnInfoEvent_(eventName, params, callback)
    if "RELEASE_HORSE" == eventName then
        self:ReleaseHorse_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerZhiHuoXi:ReleaseHorse_(callback)
    local horse = BattleCls.CDispYunTaiShenJiangHorse.new()
    horse:Init(self.side)
    horse:Hide()
    BattleStage.AddNodeToUnitLayer(horse, true)
    local pos = self.hero:GetWorldPosSandbox()
    if BattleConstants.Side.ATT == self.side then
        pos.y = pos.y + 100
    elseif BattleConstants.Side.DEF == self.side then
        pos.y = pos.y - 100
    end
    horse:SetPosSandbox(pos)
    horse:Show()
    horse:MoveForwardAndHide(400, function()
        BattleStage.RemoveNodeFromUnitLayer(horse, true)
    end)

    if nil ~= callback then callback() end
end

return PlayerZhiHuoXi