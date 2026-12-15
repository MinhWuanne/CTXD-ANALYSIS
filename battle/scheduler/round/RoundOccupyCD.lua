local RoundOccupyCD = class("RoundOccupyCD", BattleCls.CRoundBase)

function RoundOccupyCD:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    self.actOccupyCD = BattleCls.CActOccupyCD.new()
    self.actOccupyCD:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(self.actOccupyCD)

    table.insert(self.actGroups, actGroup)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    self.actOccupyCD.idx = 1
    self.actOccupyCD.groupIdx = 1
    self.actOccupyCD.roundIdx = self.idx
end

function RoundOccupyCD:Start()
    BattleCls.CRoundBase.Start(self)
end

function RoundOccupyCD:RemoveCD()
    self.actOccupyCD:RemoveCD()
end

return RoundOccupyCD