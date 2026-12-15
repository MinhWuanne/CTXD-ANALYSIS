local BattlefieldEntity = class("BattlefieldEntity")

function BattlefieldEntity:Init()
    self.display = nil

    self.disposed = false
end

function BattlefieldEntity:Dispose()
    if nil ~= self.display then
        self.display:Dispose()
    end

    self.disposed = true
end

function BattlefieldEntity:Update(delta)
      if nil ~= self.display then
--        self.display:Update(delta)
    end
end

function BattlefieldEntity:GetDisplay()
    return self.display
end

function BattlefieldEntity:SetDisplay(display)
    assert(iskindof(display, "BattlefieldDisplay"))

    if nil ~= self.display then
        self.display:Dispose()
    end

    self.display = display
end

function BattlefieldEntity:GetPosSandbox()
    if nil == self.display then return cc.p(0, 0) end
    return self.display:GetPosSandbox()
end

function BattlefieldEntity:GetWorldPosSandbox()
    if nil == self.display then return cc.p(0, 0) end
    return self.display:GetWorldPosSandbox()
end

function BattlefieldEntity:SetPosSandbox(pos)
    if nil == self.display then return end
    self.display:SetPosSandbox(pos)
end

function BattlefieldEntity:GetPosScreen(deltaX, deltaY)
    if nil == self.display then return cc.p(0, 0) end
    return self.display:GetPosScreen(deltaX, deltaY)
end

function BattlefieldEntity:MoveInSandbox(targetPos, duration, ease, easeParams, callback, ...)
    if nil == self.display then return end
    self.display:MoveInSandbox(targetPos, duration, ease, easeParams, callback, unpack{...})
end

function BattlefieldEntity:StopMoveInSandbox(blockActionOverEvent)
    if nil == self.display then return end
    self.display:StopMoveInSandbox(blockActionOverEvent)
end

return BattlefieldEntity