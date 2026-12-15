local ActModifyBuff = class("ActModifyBuff", BattleCls.CActBase)

function ActModifyBuff:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.MODIFY_BUFF
    
    self.uId = data["uId"]

    self.buff = BattleCls.CBuff.new()
    self.buff:Init(data)
end

return ActModifyBuff