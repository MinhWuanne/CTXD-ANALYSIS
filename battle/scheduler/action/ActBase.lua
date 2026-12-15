local ActBase = class("ActBase", BattleCls.CEventDispatcher)

function ActBase:Init(data, roundIdx, parentAct)
    self.childActs = {}
    self.parentAct = parentAct

    self.idx = 0                    -- index in its group
    self.groupIdx = 0
    self.roundIdx = roundIdx

    self:InitSelf_(data)
    self:InitChildren_(data)

    self.started = false
    self.finished = false
    self.childrenFinished = false

    if nil == next(self.childActs) then
        self.childrenFinished = true
    end

    self.relatedActs = {}

    self.player = nil

    BattleCls.CEventDispatcher.Init(self, self)
end

function ActBase:InitSelf_(data)
    self.srcTroop = BattleConfig.ConverMiniLoc2Loc(data["srcId"] or BattleConstants.TROOP_LOC_NONE)
    self.destTroop = BattleConfig.ConverMiniLoc2Loc(data["destId"] or BattleConstants.TROOP_LOC_NONE)
    self.type = BattleConstants.ActType.NONE
end

function ActBase:InitChildren_(data)
    local childAct = nil
    for _, childData in ipairs(data["next"] or {}) do
        childAct = ActFactory.CreateAct(childData, self.roundIdx, self)

        table.insert(self.childActs, childAct)
    end
end

function ActBase:Start(player)
    assert(false == self.started)

    BattleHelper.Trace("Action " .. tostring(self.idx) .. ": Start type=" .. self.type)

    self.player = player
    self.started = true

    self:Dispatch(BattleConstants.EventType.ACT_STARTED)
end

function ActBase:Finish()
    assert(true == self.started and false == self.finished)

    BattleHelper.Trace("Action " .. tostring(self.idx) .. ": Finish type=" .. self.type)

    self.finished = true

    if true == self.childrenFinished then
        self:Dispatch(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED)
    end

    if nil ~= self.parentAct then
        self.parentAct:OnChildActFinished(self)
    end

    self:Dispatch(BattleConstants.EventType.ACT_FINISHED)

    self.player = nil

    local actGroup = BattleScheduler.GetRound(self.roundIdx):GetActGroup(self.groupIdx)
    actGroup:OnActFinished(self.idx)
end

function ActBase:OnChildActFinished(act)
    local allChildActFinished = true
    for _, act in pairs(self.childActs) do
        if false == act.finished then
            allChildActFinished = false
            break
        end
    end

    if true == allChildActFinished then
        self.childrenFinished = true
        self:Dispatch(BattleConstants.EventType.CHILD_ACTS_FINISHED)

        if self.finished then
            self:Dispatch(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED)
        end
    end
end

function ActBase:SearchActTree(conditionFunc)
    local result = {}

    local function SearchAct(act)
        if conditionFunc(act) then
            table.insert(result, act)
        end
        for _, childAct in pairs(act.childActs) do
            SearchAct(childAct)
        end
    end

    SearchAct(self)

    return result
end

function ActBase:SearchActChildren(conditionFunc)
    local result = {}
    
    for _, childAct in pairs(self.childActs) do
        if conditionFunc(childAct) then
            table.insert(result, childAct)
        end
    end

    return result
end

function ActBase:AddRelatedAct(act)
    if false == table.indexof(self.relatedActs, act) then
        table.insert(self.relatedActs, act)
    end
end

function ActBase:Trace(layer)
    local strBuffer = ""
    local s

    if nil == layer then layer = 0 end
    local space = ""
    if layer >= 1 then
        for i = 1, layer do
            space = space .. "  ."
        end
    end

    for k, v in pairs(self) do
        if "childActs" ~= k and
            "parentAct" ~= k and
            "function" ~= type(v) and
            "table" ~= type(v) and
            "class" ~= k and
            "eventDispatcher" ~= k
        then
            if "srcTroop" == k or "destTroop" == k then
                s = space .. k .. ": " .. BattleConfig.ConverLoc2MiniLoc(v)
            else
                s = space .. k .. ": " .. tostring(v)
            end
            if nil ~= strBuffer then
                strBuffer = strBuffer .. s .. "\n"
            end
            print(s)
        end
    end

    for _, childAct in pairs(self.childActs) do
        strBuffer = strBuffer .. childAct:Trace(layer + 1)

        if nil ~= strBuffer then
            strBuffer = strBuffer .. s .. "\n"
        end
        s = space .. "-------------------------"
        print(s)
    end

    return strBuffer
end
    
return ActBase