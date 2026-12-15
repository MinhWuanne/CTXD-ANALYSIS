local ActGroup = class("ActGroup")

function ActGroup:Init(roundIdx)
    self.idx = 0
    self.roundIdx = roundIdx

    self.acts = {}

    self.started = false
    self.finished = false

    self.allActsFinished = true
end

function ActGroup:AddAct(act)
    table.insert(self.acts, act)
    self.allActsFinished = false
end

function ActGroup:GetAct(actIdx)
    return self.acts[actIdx]
end

function ActGroup:GetActs(conditionFunc)
    local acts = {}
    for _, act in self.acts do
        if true == conditionFunc(act) then
            table.insert(acts, act)
        end
    end
    return acts
end

function ActGroup:Start()
    if false == self.started then
        BattleHelper.Trace("Action Group " .. tostring(self.idx) .. ": Start")

        self.started = true

        if true == self.allActsFinished then
            self:Finish_()
        else
            for _, act in pairs(self.acts) do
                if false == act.started then
                    BattleScheduler.PlayAct(act)
                end
            end
        end
    end
end

function ActGroup:OnActFinished(actIdx)
    self.allActsFinished = true
    for _, act in pairs(self.acts) do
        if false == act.finished then
            self.allActsFinished = false
            break
        end
    end

    if true == self.allActsFinished and true == self.started then
        self:Finish_()
    end
end

function ActGroup:Finish_()
    if false == self.finished then
        BattleHelper.Trace("Action Group " .. tostring(self.idx) .. ": Finish")

        self.finished = true

        local round = BattleScheduler.GetRound(self.roundIdx)
        round:OnActGroupFinished(self.idx)
    end
end

return ActGroup