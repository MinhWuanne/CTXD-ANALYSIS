local EntityEvolvableTroopExtend = class("EntityEvolvableTroopExtend")

function EntityEvolvableTroopExtend:Init()
    self.evolvationLevel = -1
    self.evolvationChanged = false
end

function EntityEvolvableTroopExtend:Dispose()
    self.evolvationLevel = nil
    self.evolvationChanged = nil
end

function EntityEvolvableTroopExtend:GetEvolvation()
    local hasEvolved, buffCmd = self:GetData():HasBuffStatus(BattleConstants.BuffCmdStatusType.EVOLVATION)
    if hasEvolved then
        return buffCmd.level
    else
        return 0
    end
end

function EntityEvolvableTroopExtend:UpdateEvolvation(animation, callback)
    if self.evolvationLevel ~= self:GetEvolvation() then
        self.evolvationChanged = true

        if iskindof(self.display, "DispEvolvableTroopExtend") then
            self.display:UpdateEvolvation(animation, callback)
        else
            if nil ~= callback then callback() end
        end
        
    else
        if nil ~= callback then callback() end
    end
end

function EntityEvolvableTroopExtend:DoSetEvolvationAndRePreloadSkillRes_(evolvation)
    if nil ~= evolvation or self.evolvationChanged then
        self:FreeSkillRes()
        self.evolvationLevel = evolvation or self:GetEvolvation()
        self:PreLoadSkillRes()

        self.evolvationChanged = false
    end
end

return EntityEvolvableTroopExtend