local ActStolen = class("ActStolen", BattleCls.CActBase)

function ActStolen:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.STOLEN

    self.attrName = data["name"]
    self.thiefTroop = BattleConfig.ConverMiniLoc2Loc(data["targetId"])
end

return ActStolen