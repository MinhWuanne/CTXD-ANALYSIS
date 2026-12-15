local ActSectionNext = class("ActSectionNext", BattleCls.CActBase)

function ActSectionNext:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SECTION_NEXT

    self.battle = BattleCls.CBattle.new()
    self.battle:Init(data["battleInfo"], BattleScheduler.battle.type)

    self.showTroopsEnter = true
end

return ActSectionNext