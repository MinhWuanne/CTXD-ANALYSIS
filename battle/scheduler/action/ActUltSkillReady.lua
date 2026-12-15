local ActUltSkillReady = class("ActUltSkillReady", BattleCls.CActBase)

function ActUltSkillReady:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.ULTIMATE_SKILL_READY
end

return ActUltSkillReady