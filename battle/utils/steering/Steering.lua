local Steering = class("Steering", BattleCls.CEventDispatcher)

Steering.EVENT_FINISHED = "steering_finished"

function Steering:ctor()
    BattleCls.CEventDispatcher.Init(self, self)

    self.weight = 1
    self.enable = false

    self.vehicle = nil

    self.maxSpeed = 500
end

function Steering:SetVehicle(vehicle)
    self.vehicle = vehicle
end

function Steering:SetWeight(weight)
    self.weight = weight
end

function Steering:SetEnable(enable)
    self.enable = enable
end

function Steering:Update(delta)
end

function Steering:Force()
    return cc.vec3(0, 0, 0)
end

function Steering:Finish_()
    self:Dispatch(Steering.FINISHED)
end

return Steering
