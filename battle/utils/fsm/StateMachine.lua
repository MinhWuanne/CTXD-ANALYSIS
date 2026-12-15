local StateMachine = class("StateMachine")

function StateMachine:ctor(owner)
    self.owner = owner

    self.curState = nil
    self.preState = nil

    self.stateChangedFuncWithParams = nil
end

function StateMachine:Dispose()
    self.stateChangedFuncWithParams = nil

    self.curState = nil
    self.preState = nil

    self.owner = nil
end

function StateMachine:GetCurState()
    return self.curState
end

function StateMachine:ChangeState(state, ...)
    local exitTimes = 0
    while nil ~= self.curState do
        assert(exitTimes < 100)
        exitTimes = exitTimes + 1

        self.preState = self.curState
        self.curState = nil

        self.preState:Exit(self.owner)
    end

    self.curState = state

    if nil ~= self.curState then
        self.curState:Enter(self.owner, ...)
    end
end

--function StateMachine:ChangeState(state, ...)
--    if nil ~= self.curState then
--        self.curState:Exit(self.owner)
--        self.preState = self.curState
--    end

--    self.curState = state

--    if nil ~= self.curState then
--        self.curState:Enter(self.owner, ...)
--    end

--    if nil ~= self.stateChangedFuncWithParams then
--        local stateChangedFuncWithParams = self.stateChangedFuncWithParams
--        self.stateChangedFuncWithParams = nil

--        stateChangedFuncWithParams[1](unpack(stateChangedFuncWithParams[2]))
--    end
--end

--function StateMachine:SetStateChangedFuncWithParams(func, params)
--    self.stateChangedFuncWithParams = {func, params or {}}
--end

function StateMachine:RevertState()
    self:ChangeState(self.preState)
end

function StateMachine:Update(delta)
    if nil ~= self.curState then
        self.curState:Update(self.owner, delta)
    end
end

function StateMachine:Telegram(msg, ...)
    if nil ~= self.curState then
        self.curState:OnTelegram(self.owner, msg, ...)
        return true
    else
        return false
    end
end

return StateMachine