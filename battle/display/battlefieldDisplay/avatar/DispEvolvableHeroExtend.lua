local DispEvolvableHeroExtend = class("DispEvolvableHeroExtend")

function DispEvolvableHeroExtend:Init()
    self.evolvationLevel = 0
end

function DispEvolvableHeroExtend:Dispose()
    self.evolvationLevel = nil
end

function DispEvolvableHeroExtend:SetEvolvation(level, animation, callback)
    self.evolvationLevel = level
    
    if nil ~= callback then callback() end
end

return DispEvolvableHeroExtend