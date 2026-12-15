local DispEvolvableTroopExtend = class("DispEvolvableTroopExtend")

function DispEvolvableTroopExtend:Init()
    self.evolvationLevel = 0
end

function DispEvolvableTroopExtend:Dispose()
    self.evolvationLevel = nil
end

function DispEvolvableTroopExtend:UpdateEvolvation(animation, callback)
    self.evolvationLevel = self.owner:GetEvolvation()
    
    if iskindof(self.hero, "DispEvolvableHeroExtend") then
        self.hero:SetEvolvation(self.evolvationLevel, animation, callback)
    else
        if nil ~= callback then callback() end
    end
end

return DispEvolvableTroopExtend