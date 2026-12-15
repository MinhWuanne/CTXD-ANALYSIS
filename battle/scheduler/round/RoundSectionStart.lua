local RoundSectionStart = class("RoundBattleStart", BattleCls.CRoundBase)

function RoundSectionStart:Init(data, idx)
    BattleCls.CRoundBase.Init(self, data, idx)

    local actSectionStart = BattleCls.CActSectionStart.new()
    actSectionStart:Init(data, self.idx)

    local actGroup = BattleCls.CActGroup.new()
    actGroup:Init(self.idx)
    actGroup:AddAct(actSectionStart)

    table.insert(self.actGroups, actGroup)
    table.insert(self.actTrees, actSectionStart)

    actGroup.idx = 1
    actGroup.roundIdx = self.idx
    
    actSectionStart.idx = 1
    actSectionStart.groupIdx = 1
    actSectionStart.roundIdx = self.idx
end

function RoundSectionStart:Start()
    BattleCls.CRoundBase.Start(self)

    BattleUI.UpdateRoundIdx(1)
end

return RoundSectionStart