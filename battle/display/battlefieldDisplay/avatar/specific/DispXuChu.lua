local DispXuChu = class("DispXuChu", BattleCls.CDispHero, BattleCls.CDispEvolvableHeroExtend)

local EvolvationConfig =
{
    [0] = {
        action = "xuchu",
        scale = 0.9,
        color = cc.c4b(255, 255, 255, 255)
    },
    [1] = {
        action = "xuchu",
        scale = 1.2,
        color = cc.c4b(255, 255, 255, 255)
    },
    [2] = {
        action = "xuchu",
        scale = 1.2,
        color = cc.c4b(255, 127, 127, 255)
    },
    [3] = {
        action = "xuchu_evo",
        scale = 1.4,
        color = cc.c4b(255, 255, 255, 255)
    }
}

function DispXuChu:Init(owner, actionPath, actionFileName, idleActionEnabled)
    BattleCls.CDispHero.Init(self, owner, actionPath, "invisible", idleActionEnabled)
    BattleCls.CDispEvolvableHeroExtend.Init(self)
end

function DispXuChu:Dispose()
    BattleCls.CDispEvolvableHeroExtend.Dispose(self)
    BattleCls.CDispHero.Dispose(self)
end

function DispXuChu:SetDefaultScale(scale)
    self.defaultScale = cc.p(scale)
    self.avatarNode:SetScaleSandbox(cc.pMul(self.defaultScale, EvolvationConfig[self.evolvationLevel].scale))
end

function DispXuChu:GetDefaultScale()
    return self.defaultScale.x * EvolvationConfig[self.evolvationLevel].scale
end

function DispXuChu:SetEvolvation(level, animation, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    table.insert(funcs, {BattleCls.CDispEvolvableHeroExtend.SetEvolvation, self, level, animation})

    table.insert(funcs, {function(callback)
        if EvolvationConfig[level].action ~= self.actionFileName then
            self:SetActionFileName(EvolvationConfig[level].action)
        end

        local duration = animation and 0.6 or 0
        local zoom = wolf.DoScaleTo:Create(duration, cc.pMul(self.defaultScale, EvolvationConfig[level].scale).x)
        local changeColor = wolf.DoTintTo:Create(duration, EvolvationConfig[level].color.r, EvolvationConfig[level].color.g, EvolvationConfig[level].color.b)
        local spawn = wolf.DoSpawn:Create(zoom, changeColor)

        self.avatarNode:RunAction(spawn, {BattleConstants.WolfActionType.SCALE, BattleConstants.WolfActionType.COLOR}, callback)
    end})

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

return DispXuChu