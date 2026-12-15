local ActUltSkillEnd = class("ActUltSkillEnd", BattleCls.CActBase)

function ActUltSkillEnd:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.ULITMATE_SKILL_END

    self.interrupted = data["interrupted"]
end

return ActUltSkillEnd