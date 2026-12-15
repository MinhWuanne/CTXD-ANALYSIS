local SteeringFlee = class("SteeringFlee", require "src.app.battle.utils.steering.Steering")

function SteeringFlee:ctor()
    self.super.ctor(self)

    self.target = nil
end
function SteeringFlee:SetParams(target, fearDistance, maxSpeed)
    self.target = target
    if iskindof(self.target, "Vehicle") then
        self.target:AddEventListener(self.target.EVENT_DISPOSED, function() self:Finish_() end)
    end

    self.fearDistance = fearDistance
    self.fearDistanceSquared = self.fearDistance * self.fearDistance
    
    if nil ~= maxSpeed then
        self.maxSpeed = maxSpeed
    end
end

function SteeringFlee:Force()
    local targetPos
    if iskindof(self.target, "Vehicle") then
        targetPos = self.target:GetPos()
    else
        targetPos = self.target
    end

    local awayFromTarget = cc.vec3GetSub(self.vehicle:GetPos(), targetPos)
    local distanceSquared = cc.vec3GetLengthSquared(awayFromTarget)

    if distanceSquared > self.fearDistanceSquared then
        return cc.vec3(0, 0, 0)
    end

    local velocityDesired = cc.vec3Scale(cc.vec3GetNormalize(awayFromTarget), self.maxSpeed)
    assert(velocityDesired)
    return cc.vec3GetSub(velocityDesired, self.vehicle.velocity)
end

return SteeringFlee
