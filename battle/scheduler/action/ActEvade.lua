local ActEvade = class("ActEvade", BattleCls.CActBase)

function ActEvade:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.EVADE
end

return ActEvade