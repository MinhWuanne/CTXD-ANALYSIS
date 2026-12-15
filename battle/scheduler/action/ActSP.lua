local ActSP = class("ActSP", BattleCls.CActBase)

function ActSP:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SP

    self.deltaSP = data["sp"]
end

return ActSP