local PlayerBase = class("PlayerBase")

function PlayerBase:Init()
    self.act = nil
    self.controlRound = false

    self.relatedActs = {}

    self.duration = 0
end

function PlayerBase:Run(act, ...)
    self.act = act

    self.act:Start(self)

    self:DoRun_(...)
end

function PlayerBase:Update(delta)
    
end

function PlayerBase:ControlRoundWithAct_()
    if nil ~= self.act and false == self.controlRound then
        local round = BattleScheduler.GetRound(self.act.roundIdx)
        round:AddControllerAct(self.act)

        self.controlRound = true
    end
end

function PlayerBase:DoRun_(...)
    DelayCallMgr.DelayCall(PlayerBase.FinishAct_, 0.1, self)
end

function PlayerBase:FinishAct_()
    if true == self.controlRound then
        local round = BattleScheduler.GetRound(self.act.roundIdx)
        round:RemoveControllerAct(self.act)

        self.controlRound = false
    end

    self.act:Finish()
    self.act = nil
end

function PlayerBase:PlayChildActs_(acts, callback, ...)
    if nil == next(acts) then
        if nil ~= callback then callback() end
    else
        local numActFinished = 0
        local function OnActFinished(act)
            act:RemoveEventListener(BattleConstants.EventType.ACT_FINISHED, OnActFinished)

            numActFinished = numActFinished + 1
            if numActFinished == #acts then
                if nil ~= callback then callback() end
            end
        end

        for _, act in pairs(acts) do
            act:AddEventListener(BattleConstants.EventType.ACT_FINISHED, OnActFinished)
            self:PlayChildAct_(act, ...)
        end
    end
end

function PlayerBase:PlayChildAct_(act, ...)
    local args = {...}

    self:BeroreActRun_(act, function()
        self:OnActRun_(act, BattleScheduler.PlayAct(act, self.act, unpack(args)))
    end)
end

function PlayerBase:BeroreActRun_(act, callback)
    if nil ~= callback then callback() end
end

function PlayerBase:OnActRun_(act, player)
end

------------------------------------------------------

function PlayerBase:RunLeftChildActs_(sequence, locsExcept, callback)
    if nil == locsExcept then locsExcept = {} end

    local acts = {}
    for _, act in pairs(self.act.childActs) do
        if false == act.started and false == table.indexof(locsExcept, act.srcTroop) then
            table.insert(acts, act)
        end
    end

    if nil == next(acts) then
        if nil ~= callback then callback() end
        return
    end

    if BattleConstants.PlayActSequence.SYNC == sequence then
        self:PlayChildActs_(acts, callback)

    elseif BattleConstants.PlayActSequence.STEP == sequence then
        local funcChain = FuncChainMgr.GetFuncChain()
        for _, act in pairs(acts) do
            funcChain:PushFunc(BattleCls.CPlayerBase.PlayChildActs_, self, {act})
        end
        funcChain:Run(callback)
    end
end

function PlayerBase:WaitAllChildActFinishedAndFinishSelf_(callback)
    local function OnAllChildActsFinished()
        self.act:RemoveEventListener(BattleConstants.EventType.CHILD_ACTS_FINISHED, OnAllChildActsFinished)
        if nil ~= callback then callback() end
        self:FinishAct_()

    end

    if true == self.act.childrenFinished then
        if nil ~= callback then callback() end
        self:FinishAct_()
    else
        self.act:AddEventListener(BattleConstants.EventType.CHILD_ACTS_FINISHED, OnAllChildActsFinished)
    end
end

function PlayerBase:RunRealtedActs_(sequence, callback)
    if BattleConstants.PlayActSequence.SYNC == sequence then
        self:PlayChildActs_(self.act.relatedActs, callback)

    elseif BattleConstants.PlayActSequence.STEP == sequence then
        local funcChain = FuncChainMgr.GetFuncChain()
        for _, act in pairs(self.act.relatedActs) do
            funcChain:PushFunc(BattleCls.CPlayerBase.PlayChildActs_, self, {act})
        end
        funcChain:Run(callback)
    end
end

return PlayerBase