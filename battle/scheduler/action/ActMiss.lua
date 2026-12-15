local ActMiss = class("ActMiss", BattleCls.CActBase)

function ActMiss:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.MISS
end

return ActMiss