local DispChariot = class("DispChariot", BattleCls.CDispHero)

function DispChariot:PrepareSkill(skillInfo, skillType, callback)
    assert(BattleConstants.SkillType.CHARIOT == skillType)

    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SKILL_NAME_WITH_PIC)
    textNode:Show(self:GetShowTextPos(), skillInfo.skillName, "chariot", skillInfo.skillPic, nil, 2, self:GetShowTextOwner(), nil)

    if nil ~= callback then DelayCallMgr.DelayCall(callback, 0.3) end
end

function DispChariot:ReleaseSkill(skillInfo, skillType, targetLoc, onReleasingFunc, callback)
    assert(BattleConstants.SkillType.CHARIOT == skillType)

    if self.owner.owner:GetData().isRangeTroop then
        self:PlaySkill(onReleasingFunc, callback)
    else
        if nil ~= onReleasingFunc then onReleasingFunc() end
        if nil ~= callback then callback() end
    end
end

function DispChariot:FinishSkill(skillInfo, skillType, callback)
    assert(BattleConstants.SkillType.CHARIOT == skillType)

    if nil ~= callback then callback() end
end

------------------------------------------------

function DispChariot:EnterUltimateSkillCasting(callback)
    if nil ~= callback then
        DelayCallMgr.DelayCall(callback, 0.2)
    end
end

function DispChariot:QuitUltimateSkillCasting(interrupted, callback)
    if nil ~= callback then callback() end
end

------------------------------------------------

function DispChariot:GetShowTextPos()
    return self:GetPosScreen(nil, 200)
end

function DispChariot:GetShowTextOwner()
    return self
end

------------------------------------------------

return DispChariot