local SteeringSeek = class("SteeringSeek", require "src.app.battle.utils.steering.Steering")

function SteeringSeek:ctor()
    self.super.ctor(self)

    self.target = nil
end

function SteeringSeek:SetParams(target, maxSpeed)
    self.target = target
    if iskindof(self.target, "Vehicle") then
        self.target:AddEventListener(self.target.EVENT_DISPOSED, function() self:Finish_() end)
    end
    
    if nil ~= maxSpeed then
        self.maxSpeed = maxSpeed
    end
end

function SteeringSeek:Force()
    local targetPos
    if iskindof(self.target, "Vehicle") then
        targetPos = self.target:GetPos()
    else
        targetPos = self.target
    end

    local velocityDesired = cc.vec3Scale(cc.vec3Normalize(cc.vec3GetSub(targetPos, self.vehicle:GetPos())), self.maxSpeed)

    return cc.vec3GetSub(velocityDesired, self.vehicle.velocity)
end

return SteeringSeek
