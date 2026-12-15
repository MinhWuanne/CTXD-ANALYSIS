local DispZhuGeLiang = class("DispZhuGeLiang", BattleCls.CDispHero, BattleCls.CDispEvolvableHeroExtend)

function DispZhuGeLiang:Init(owner, actionPath, actionFileName, idleActionEnabled)
    BattleCls.CDispHero.Init(self, owner, actionPath, actionFileName, idleActionEnabled)
    BattleCls.CDispEvolvableHeroExtend.Init(self)
end

function DispZhuGeLiang:Dispose()
    BattleCls.CDispEvolvableHeroExtend.Dispose(self)
    BattleCls.CDispHero.Dispose(self)
end

function DispZhuGeLiang:SetEvolvation(level, animation, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}
    
    table.insert(funcs, {BattleCls.CDispEvolvableHeroExtend.SetEvolvation, self, level, animation})
    if level > 0 and animation then
        table.insert(funcs, {function(callback)
            self:PlayEightDiagrams_(level, callback)
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function DispZhuGeLiang:PlayEightDiagrams_(level, callback)
    self:PlayEffectsByConfig(SkillEffectTable.eightDiagrams.evolve,
        self.owner:GetSide(), BattleConstants.TROOP_LOC_NONE, nil, nil, callback)
end

return DispZhuGeLiang