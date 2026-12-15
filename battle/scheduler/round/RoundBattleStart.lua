local RoundBattleStart = class("RoundBattleStart", BattleCls.CRoundBase)

function RoundBattleStart:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    local actBattleStart = BattleCls.CActBattleStart.new()
    actBattleStart:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(actBattleStart)

    table.insert(self.actGroups, actGroup)
    table.insert(self.actTrees, actBattleStart)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    actBattleStart.idx = 1
    actBattleStart.groupIdx = 1
    actBattleStart.roundIdx = self.idx
end

function RoundBattleStart:Start()
    BattleCls.CRoundBase.Start(self)

    BattleUI.UpdateRoundIdx(1)
end

return RoundBattleStart