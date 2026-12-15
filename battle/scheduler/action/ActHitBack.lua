local ActHitBack = class("ActHitBack", BattleCls.CActBase)

function ActHitBack:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.HIT_BACK

    self.skillType = BattleConstants.SkillType.HIT_BACK

    self.targetSelectType = BattleConstants.SkillTargetType.SINGLE
    self.targetTroop = BattleConfig.ConverMiniLoc2Loc(data["destId"])
end

return ActHitBack