local BCEvolvationPlayer = class("BCEvolvationPlayer", BattleCls.CBCStatusPlayer)

function BCEvolvationPlayer:Play_(showText)
    assert(not self.played)

    self:UpdateEvolvation_(showText)

    BattleCls.CBCStatusPlayer.Play_(self, showText)
end

function BCEvolvationPlayer:FadeOut_(duration, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    
    funcChain:PushFuncsCallbackLast({function(callback)
        self.buffCmd.level = 0
        self:UpdateEvolvation_(true, callback)
    end},
    {function(callback)
        BattleCls.CBCStatusPlayer.FadeOut_(self, 0, callback)
    end})
    
    funcChain:Run(callback)
end

function BCEvolvationPlayer:PlayModified(callback)
    if self.played then
        self:UpdateEvolvation_(true, callback)
    else
        if nil ~= callback then callback() end
    end
end

function BCEvolvationPlayer:UpdateEvolvation_(animation, callback)
    self.troopEntity:UpdateEvolvation(animation, callback)
end

return BCEvolvationPlayer