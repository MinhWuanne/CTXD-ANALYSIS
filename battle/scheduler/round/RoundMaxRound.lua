local RoundMaxRound = class("RoundMaxRound", BattleCls.CRoundBase)

function RoundMaxRound:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    local actMaxRound = BattleCls.CActMaxRound.new()
    actMaxRound:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(actMaxRound)

    table.insert(self.actGroups, actGroup)
    table.insert(self.actTrees, actMaxRound)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    actMaxRound.idx = 1
    actMaxRound.groupIdx = 1
    actMaxRound.roundIdx = self.idx
end

return RoundMaxRound