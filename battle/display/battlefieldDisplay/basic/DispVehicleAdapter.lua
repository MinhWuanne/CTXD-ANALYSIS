local DispVehicleAdapter = class("DispVehicleAdapter", BattleCls.CBattlefieldDisplay)

function DispVehicleAdapter:Init(nodeBattlefield, name, mess, maxSpeed, maxForce, friction)
    BattleCls.CBattlefieldDisplay.Init(self, nodeBattlefield, name)

    self.vehicle = BattleCls.CVehicle.new(mess, maxSpeed, maxForce, friction)

     self.vehicleEnabled = true
end

function DispVehicleAdapter:Dispose()
    self.vehicle:Dispose()
    self.vehicle = nil

    self.vehicleEnabled = nil

    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function DispVehicleAdapter:Update(delta)
    if self.vehicleEnabled then
        local pos = self:GetWorldPosSandbox()
        local height = self:GetWorldHeight()
        self.vehicle:SetPos(cc.vec3(pos.x, pos.y, height))

        if self.vehicle:IsActive() then
            self.vehicle:Update(delta)

            if cc.vec3GetLengthSquared(self.vehicle.displacement) > 1 then
                local pos = self.vehicle:GetPos()
                self:SetWorldPosSandbox(cc.p(pos.x, pos.y))
                self:SetWorldHeight(pos.z)
            end
        end
    end

    BattleCls.CBattlefieldDisplay.Update(self, delta)
end

function DispVehicleAdapter:SetVehicleEnabled(enabled)
    self.vehicleEnabled = enabled
end

function DispVehicleAdapter:GetVehicle()
    return self.vehicle
end

return DispVehicleAdapter