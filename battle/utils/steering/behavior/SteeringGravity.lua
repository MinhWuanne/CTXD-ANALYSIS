local SteeringGravity = class("SteeringGravity", require "src.app.battle.utils.steering.Steering")

SteeringGravity.TOUCH_GROUND = "touch_ground"

function SteeringGravity:ctor()
    self.super.ctor(self)

    self.g = 400
end

function SteeringGravity:SetParams(g)
    self.g = g
end

function SteeringGravity:Update(delta)
    if self.vehicle:GetPos().z <= 0 then
        self.vehicle:GetPos().z = 0
        self:Dispatch(SteeringGravity.TOUCH_GROUND)
    end
end

function SteeringGravity:Force()
    if self.vehicle:GetPos().z > 0 then
        return cc.vec3(0, 0, -self.g * self.vehicle.mess)
    else
        return cc.vec3(0, 0, 0)
    end
end

return SteeringGravity