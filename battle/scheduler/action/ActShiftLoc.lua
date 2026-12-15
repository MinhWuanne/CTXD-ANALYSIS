local ActShiftLoc = class("ActShiftLoc", BattleCls.CActBase)

function ActShiftLoc:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SHIFT_LOC

    self.newLoc = BattleConfig.ConverMiniLoc2Loc(data["newId"])
end

return ActShiftLoc