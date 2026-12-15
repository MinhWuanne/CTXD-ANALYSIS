local ActSPSeal = class("ActSPSeal", BattleCls.CActBase)

function ActSPSeal:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SP_SEAL

    self.deltaSP = data["sp"]
    self.sealBuffUId = data["uid"]
end

return ActSPSeal