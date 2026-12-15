local ActRecover = class("ActRecover", BattleCls.CActBase)

function ActRecover:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.RECOVER

    self.recover = -data["hp"]
end

return ActRecover