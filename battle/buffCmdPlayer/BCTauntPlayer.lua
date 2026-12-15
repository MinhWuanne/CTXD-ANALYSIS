local BCTauntPlayer = class("BCTauntPlayer", BattleCls.CBCStatusPlayer)

function BCTauntPlayer:Play_(showText)
    assert(not self.played)

    self.troopEntity:GetDisplay():GetHero():SetTaunt(true, showText)

    BattleCls.CBCStatusPlayer.Play_(self, showText)
end

function BCTauntPlayer:FadeOut_(duration, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    
    funcChain:PushFuncsCallbackLast({function(callback)
        self.troopEntity:GetDisplay():GetHero():SetTaunt(false, true, callback)
    end},
    {function(callback)
        BattleCls.CBCStatusPlayer.FadeOut_(self, 0, callback)
    end})
    
    funcChain:Run(callback)
end

return BCTauntPlayer