local PlayerYinYangLianJi = class("PlayerYinYangLianJi", BattleCls.CPlayerCommonSkill)

function PlayerYinYangLianJi:OnSkillReleasing_(event)
end

function PlayerYinYangLianJi:OnInfoEvent_(eventName, params, callback)
    if "ATTACK" == eventName then
        self:Attack_(params.combo, callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerYinYangLianJi:Attack_(combo, callback)
    if combo > 1 then
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.COMBO)
        textNode:Show(self.targetTroopDisplay:GetShowTextPos(), combo, 1, nil, nil)
    end

    self:RunNextHitActGroup_(callback)
end

return PlayerYinYangLianJi