local SteeringArrive = class("SteeringArrive", require "src.app.battle.utils.steering.Steering")

function SteeringArrive:ctor()
    self.super.ctor(self)

    self.target = nil
end

function SteeringArrive:Update(delta)
    local targetPos
    if iskindof(self.target, "Vehicle") then
        targetPos = self.target:GetPos()
    else
        targetPos = self.target
    end

    local toTarget = cc.vec3GetSub(targetPos, self.vehicle:GetPos())
    
    local distanceSquared = cc.vec3GetLengthSquared(toTarget)
    if distanceSquared <= self.arrivalDistanceSquared then
        self:Finish_()
    end

    self.super.Update(self, delta)
end

function SteeringArrive:SetParams(target, slowDownDistance, arrivalDistance, maxSpeed)
    self.target = target
    if iskindof(self.target, "Vehicle") then
        self.target:AddEventListener(self.target.EVENT_DISPOSED, function() self:Finish_() end)
    end

    self.slowDownDistance = slowDownDistance
    self.arrivalDistance = arrivalDistance

    self.slowDownDistanceSquared = self.slowDownDistance * self.slowDownDistance
    self.arrivalDistanceSquared = self.arrivalDistance * self.arrivalDistance

    if nil ~= maxSpeed then
        self.maxSpeed = maxSpeed
    end
end

function SteeringArrive:Force()
    local targetPos
    if iskindof(self.target, "Vehicle") then
        targetPos = self.target:GetPos()
    else
        targetPos = self.target
    end

    local toTarget = cc.vec3GetSub(targetPos, self.vehicle:GetPos())
    local distanceSquared = cc.vec3GetLengthSquared(toTarget)

    local velocityDesired
    if distanceSquared > self.slowDownDistanceSquared then
        velocityDesired = cc.vec3Scale(cc.vec3GetNormalize(toTarget), self.maxSpeed)
    else
        velocityDesired = cc.vec3Scale(cc.vec3Normalize(cc.vec3GetSub(toTarget, self.vehicle.velocity)), self.maxSpeed)
    end

    return cc.vec3GetSub(velocityDesired, self.vehicle.velocity)
end

return SteeringArrive
