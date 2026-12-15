local ActSolo = class("ActSolo", BattleCls.CActBase)

function ActSolo:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SOLO

    self.targetTroop = BattleConfig.ConverMiniLoc2Loc(data["destId"])
    self.soloWin = data["attWin"]

    self.dialogs = {}
    self.dialogs[1] = data["attDialog"]
    self.dialogs[2] = data["defDialog"]
end

return ActSolo