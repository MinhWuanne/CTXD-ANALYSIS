local RoundBattleNext = class("RoundBattleNext", BattleCls.CRoundBase)

function RoundBattleNext:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    self.duration = 1.5

    local actBattleNext = BattleCls.CActBattleNext.new()
    actBattleNext:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(actBattleNext)

    table.insert(self.actGroups, actGroup)
    table.insert(self.actTrees, actBattleNext)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    actBattleNext.idx = 1
    actBattleNext.groupIdx = 1
    actBattleNext.roundIdx = self.idx
end

return RoundBattleNext