DelayCallMgr = DelayCallMgr or {}

DelayCallMgr.NEXT_FRAME = 1e-7
DelayCallMgr.DELAY_CALL_NONE = -1

local _tableInsert = table.insert
local _tableRemove = table.remove
local _mathFloor = math.floor

function DelayCallMgr.Start()
    DelayCallMgr.delayCallsArray = {}
    DelayCallMgr.delayCallsMap = {}
    DelayCallMgr.nextId = 0

    DelayCallMgr.delayCallsArrayPool = {}

    DelayCallMgr.paused = false
end

function DelayCallMgr.End()
    DelayCallMgr.delayCallsArray = nil
    DelayCallMgr.delayCallsMap = nil
    DelayCallMgr.nextId = nil

    DelayCallMgr.delayCallsArrayPool = nil

    DelayCallMgr.paused = nil
end

function DelayCallMgr.Pause()
    DelayCallMgr.paused = true
end

function DelayCallMgr.Resume()
    DelayCallMgr.paused = false
end

function DelayCallMgr.Update(delta)
    if DelayCallMgr.paused then return end

    local delayCallsToCall = {}

    local delayCall
    local p, q, m
    for i = #DelayCallMgr.delayCallsArray, 1, -1 do
        delayCall = DelayCallMgr.delayCallsArray[i]
        delayCall.index = i
        
        if delayCall.cancelled then
            _tableRemove(DelayCallMgr.delayCallsArray, i)
            DelayCallMgr.delayCallsMap[delayCall.id] = nil

            _tableInsert(DelayCallMgr.delayCallsArrayPool, delayCall)
        
        elseif delayCall:CheckDelay(delta) then
            p = 0
            q = #delayCallsToCall - 1
            m = _mathFloor((p + q) / 2)
            while p <= q do
                if delayCall.delay > delayCallsToCall[m + 1].delay then
                    p = m + 1
                elseif delayCall.delay == delayCallsToCall[m + 1].delay then
                    if delayCall.index > delayCallsToCall[m + 1].index then
                        p = m + 1
                    else
                        q = m - 1
                    end
                else
                    q = m - 1
                end
                m = _mathFloor((p + q) / 2)
            end

            _tableInsert(delayCallsToCall, p + 1, delayCall)
            
            _tableRemove(DelayCallMgr.delayCallsArray, i)
        end
    end

    for _, delayCall in pairs(delayCallsToCall) do
        if not delayCall.cancelled then
            delayCall:Call()
        end
        DelayCallMgr.delayCallsMap[delayCall.id] = nil
        _tableInsert(DelayCallMgr.delayCallsArrayPool, delayCall)
    end
end

function DelayCallMgr.DelayCall(func, delay, ...)
    if delay <= 0 then
        func(...)
        return nil
    
    else
        local delayCall = _tableRemove(DelayCallMgr.delayCallsArrayPool, 1)
        if nil == delayCall then
            delayCall = (require "src.app.battle.utils.delayCall.DelayCall").new()
        end

        delayCall:Init(DelayCallMgr.nextId, func, delay, ...)

        _tableInsert(DelayCallMgr.delayCallsArray, delayCall)

        DelayCallMgr.delayCallsMap[DelayCallMgr.nextId] = delayCall
        DelayCallMgr.nextId = DelayCallMgr.nextId + 1

        return DelayCallMgr.nextId - 1
    end
end

function DelayCallMgr.CancelDelayCall(delayCallId)
    if DelayCallMgr.DELAY_CALL_NONE == delayCallId then return end

    local delayCall = DelayCallMgr.delayCallsMap[delayCallId]
    if delayCall then
        delayCall:Cancel()
    end
end

function DelayCallMgr.PauseDelayCall(delayCallId)
    if DelayCallMgr.DELAY_CALL_NONE == delayCallId then return end

    local delayCall = DelayCallMgr.delayCallsMap[delayCallId]
    if delayCall then
        delayCall:Pause()
    end
end

function DelayCallMgr.ResumeDelayCall(delayCallId)
    if DelayCallMgr.DELAY_CALL_NONE == delayCallId then return end

    local delayCall = DelayCallMgr.delayCallsMap[delayCallId]
    if delayCall then
        delayCall:Resume()
    end
end