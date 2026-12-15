local RoundBase = class("RoundBase", BattleCls.CEventDispatcher)

function RoundBase:Init(data, idx)
    self.idx = idx

    self.type = data["type"]

    self.actTrees = {}
    self.actGroups = {}

    self.actGroupIdxCur = nil

    self.controllerActs = {}

    self.started = false
    self.finished = false

    BattleCls.CEventDispatcher.Init(self, self)
end

function RoundBase:GetActGroup(groupIdx)
    return self.actGroups[groupIdx]
end

function RoundBase:Start()
    BattleHelper.Trace("Round " .. self.idx .. ": Start type=" .. self.type)

    self.startTimestamp = os.clock()
    self.started = true

    self:StartNextActGroup_()
end

function RoundBase:OnActGroupFinished(groupIdx)
    assert(self.actGroupCur.idx == groupIdx)
    self.actGroupCur = nil
    
    if false == self.finished and nil == next(self.controllerActs) then
        self:StartNextActGroup_()
    end
end

function RoundBase:AddControllerAct(act)
    if false == table.indexof(self.controllerActs, act) then
        BattleHelper.Trace("Round " .. self.idx .. ": Control Act Added")

        table.insert(self.controllerActs, act)
    end
end

function RoundBase:RemoveControllerAct(act)
    local idx = table.indexof(self.controllerActs, act)
    assert(false ~= idx)

    table.remove(self.controllerActs, idx)

    if nil == next(self.controllerActs) and nil == self.actGroupCur then
        self:StartNextActGroup_()
    end

    BattleHelper.Trace("Round " .. self.idx .. ": Control Act Removed")
end

function RoundBase:StartNextActGroup_()
    local allActGroupFinished = true
    for _, actGroup in pairs(self.actGroups) do
        if false == actGroup.started then
            self.actGroupCur = actGroup
            self.actGroupCur:Start()

            allActGroupFinished = false
            break
        else
            if false == actGroup.finished then
                allActGroupFinished = false
            end
        end
    end

    if true == allActGroupFinished then
        self:FinishRound_()
    end
end

function RoundBase:FinishRound_()
    self.finished = true
    BattleHelper.Trace("Round " .. self.idx .. ": Finish type=" .. self.type)

    self:Dispatch(BattleConstants.EventType.ROUND_FINISHED)

    BattleScheduler.OnRoundFinished(self.idx)
end

function RoundBase:Trace()
    local strBuffer = ""

    for _, act in pairs(self.actTrees) do
        strBuffer = strBuffer .. act:Trace(0)
    end
    
    return strBuffer
end

function RoundBase:TraceUnFinished()
    for _, act in pairs(self.actTrees) do
        if not act.finished or not act.childrenFinished then
            return act:Trace(0)
        end
    end

    return ""
end

return RoundBase