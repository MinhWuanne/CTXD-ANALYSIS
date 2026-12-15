local ActEightDiagrams = class("ActEightDiagrams", BattleCls.CActBase)

function ActEightDiagrams:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.EIGHT_DIAGRAMS

    self.skillType = BattleConstants.SkillType.EIGHT_DIAGRAMS

    self.targetSelectType = BattleConstants.SkillTargetType.ALL
    self.targetTroop = 0

    self.showPrepare = true
    self.showFinish = true
end

return ActEightDiagrams