local DelayCall = class("DelayCall")

function DelayCall:Init(id, func, delay, ...)
    assert(nil ~= func and "function" == type(func))

    self.id = id
    self.delay = delay

    self.func = func
    self.args = {...}

    self.paused = false
    self.cancelled = false

    if false and ConstantConfig.isDebug then
        self.dump = debug.traceback()
    end
end

function DelayCall:CheckDelay(delta)
    if self.cancelled or self.paused then
        return false
    else
        self.delay = self.delay - delta
        return self.delay <= 0
    end
end

function DelayCall:Call()
    assert(false == self.cancelled)

    if false and ConstantConfig.isDebug then
        xpcall(function() self.func(unpack(self.args)) end, function()
            print("delaycall error " .. self.dump)
        end)
    else
        self.func(unpack(self.args))
        
    end

    self.func = nil
    self.args = nil
end

function DelayCall:Cancel()
    self.cancelled = true

    self.func = nil
    self.args = nil
end

function DelayCall:Pause()
    self.paused = true
end

function DelayCall:Resume()
    self.paused = false
end

return DelayCall