local RoundBattleEnd = class("RoundBattleEnd", BattleCls.CRoundBase)

function RoundBattleEnd:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    local actBattleEnd = BattleCls.CActBattleEnd.new()
    actBattleEnd:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(actBattleEnd)

    table.insert(self.actGroups, actGroup)
    table.insert(self.actTrees, actBattleEnd)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    actBattleEnd.idx = 1
    actBattleEnd.groupIdx = 1
    actBattleEnd.roundIdx = self.idx
end

return RoundBattleEnd