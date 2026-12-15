local ActDodge = class("ActDodge", BattleCls.CActBase)

function ActDodge:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.DODGE
end

return ActDodge