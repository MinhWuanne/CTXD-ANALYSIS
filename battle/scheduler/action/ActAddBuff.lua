local ActAddBuff = class("ActAddBuff", BattleCls.CActBase)

function ActAddBuff:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.ADD_BUFF

    self.buffId = data["buffId"]
    self.uId = data["uId"]

    self.buff = BattleCls.CBuff.new()
    self.buff:Init(data)
end

return ActAddBuff