require "src.app.battle.utils.steering.Vec3Extend"

local Vehicle = class("Vehicle", BattleCls.CEventDispatcher)

Vehicle.EVENT_DISPOSED = "disposed"

function Vehicle:ctor(mess, maxSpeed, maxForce, friction)
    BattleCls.CEventDispatcher:Init(self)

    self.mess = mess or 1
    self.maxSpeed = maxSpeed
    self.maxForce = maxForce
    self.friction = friction or 1
    
    self.pos = cc.vec3(0, 0, 0)
    self.displacement = cc.vec3(0, 0, 0)
    self.velocity = cc.vec3(0, 0, 0)
    self.acceleration = cc.vec3(0, 0, 0)

    self.steerings = {}

    self.force = cc.vec3(0, 0, 0)

    self.reCalcForceDeltaTime = 0
    self.reCalcForceInterval = 0.05
end

function Vehicle:Dispose()
    self.steerings = nil

    self:Dispatch(Vehicle.EVENT_DISPOSED)
end

function Vehicle:Update(delta)
    local steerings = table.copy(self.steerings)
    for _, steering in pairs(steerings) do
        if false ~= table.indexof(self.steerings, steering) then
            steering:Update(delta)
        end
    end

    self.reCalcForceDeltaTime = self.reCalcForceDeltaTime + delta

    if self.reCalcForceDeltaTime >= self.reCalcForceInterval then
        self.force = cc.vec3(0, 0, 0)
        for _, steering in pairs(self.steerings) do
            if true == steering.enable then
                cc.vec3Add(self.force, cc.vec3GetScale(steering:Force(), steering.weight))
            end
        end

        if self.friction > 0 and cc.vec3GetLengthSquared(self.velocity) > 1 then
            cc.vec3Add(self.force, cc.vec3Scale(cc.vec3GetNormalize(self.velocity), - self.friction * self.mess))
        end

        if nil ~= self.maxForce then
            cc.vec3ClampMagnitude(self.force, self.maxForce)
        end

        self.acceleration = cc.vec3GetScale(self.force, 1 / self.mess)

        self.reCalcForceDeltaTime = 0
    end

    cc.vec3Add(self.velocity, cc.vec3GetScale(self.acceleration, delta))
    if nil ~= self.maxSpeed then
        cc.vec3ClampMagnitude(self.velocity, self.maxSpeed)
    end

    self.displacement = cc.vec3GetScale(self.velocity, delta)

    cc.vec3Add(self.pos, self.displacement)
end

function Vehicle:GetPos()
    return self.pos
end

function Vehicle:SetPos(pos)
    self.pos.x = pos.x
    self.pos.y = pos.y
    self.pos.z = pos.z
end

function Vehicle:GetVelocity()
    return self.velocity
end

function Vehicle:AddSteering(steering, autoEnable)
    if nil == autoEnable then autoEnable = true end

    if false == table.indexof(self.steerings, steering) then
        steering:SetVehicle(self)
        table.insert(self.steerings, steering)

        if true == autoEnable then
            steering:SetEnable(true)
        end

        steering:AddEventListener(steering.EVENT_FINISHED, function()
            self:RemoveSteering(steering)
        end)

        self.reCalcForceDeltaTime = self.reCalcForceInterval
    end
end

function Vehicle:RemoveSteering(steering)
    local idx = table.indexof(self.steerings, steering)
    if false ~= idx then
        table.remove(self.steerings, idx)
        steering:SetVehicle(nil)

        self.reCalcForceDeltaTime = self.reCalcForceInterval
    end
end

function Vehicle:RemoveAllSteerings()
    for _, steering in pairs(self.steerings) do
        steering:SetVehicle(nil)
    end
    self.steerings = {}

    self.reCalcForceDeltaTime = self.reCalcForceInterval
end

function Vehicle:ResetVelocity()
    self.velocity = cc.vec3(0, 0, 0)

    self.reCalcForceDeltaTime = self.reCalcForceInterval
end

function Vehicle:IsActive()
    if self.friction > 0 and cc.vec3GetLengthSquared(self.velocity) > 1 then
        return true
    end

    for _, steering in pairs(self.steerings) do
        if true == steering.enable then
            return true
        end
    end

    return false
end

return Vehicle