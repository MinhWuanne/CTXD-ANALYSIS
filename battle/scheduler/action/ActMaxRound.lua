local ActMaxRound = class("ActMaxRound", BattleCls.CActBase)

function ActMaxRound:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.MAX_ROUND

    if data["isAttForceWin"] then
        self.winSide = BattleConstants.Side.ATT
    else
        self.winSide = BattleConstants.Side.DEF
    end

    self.winnersHP = {}
    for _, winnerInfo in pairs(data["winUnites"]) do
        self.winnersHP[BattleConfig.ConverMiniLoc2Loc(winnerInfo["id"])] = winnerInfo["hp"]
    end
end

return ActMaxRound