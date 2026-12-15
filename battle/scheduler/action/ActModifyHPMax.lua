local ActModifyHPMax = class("ActModifyHPMax", BattleCls.CActBase)

function ActModifyHPMax:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.MODIFY_HP_MAX
    
    self.hpMax = data["maxHp"]
end

return ActModifyHPMax