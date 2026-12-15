local ActRemoveBuff = class("ActRemoveBuff", BattleCls.CActBase)

function ActRemoveBuff:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.REMOVE_BUFF

    self.id = data["buffId"]
    self.uId = data["uId"]
end

return ActRemoveBuff