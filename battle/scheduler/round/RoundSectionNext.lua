local RoundSectionNext = class("RoundSectionNext", BattleCls.CRoundBase)

function RoundSectionNext:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    self.duration = 1.5

    local actSectionNext = BattleCls.CActSectionNext.new()
    actSectionNext:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(actSectionNext)

    table.insert(self.actGroups, actGroup)
    table.insert(self.actTrees, actSectionNext)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    actSectionNext.idx = 1
    actSectionNext.groupIdx = 1
    actSectionNext.roundIdx = self.idx
end

return RoundSectionNext