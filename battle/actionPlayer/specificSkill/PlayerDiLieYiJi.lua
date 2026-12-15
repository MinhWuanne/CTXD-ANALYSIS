local PlayerDiLieYiJi = class("PlayerDiLieYiJi", BattleCls.CPlayerCommonSkill)

function PlayerDiLieYiJi:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    self.streakFrom = self.hero

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerDiLieYiJi:OnInfoEvent_(eventName, params, callback)
    if "START" == eventName then
        self:RunHits_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerDiLieYiJi:RunHits_(callback)
    local function RunHitOnce(i, callback)
        local loc = self.actGroupsOfHit[i].actBatches[1].srcTroop
        local streakTo = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc):GetDisplay()

        local node = display
        local node = display.newParticle()
        node:SetFileInfo("Data/Art/Particle/battle/streak.particle")
        node:SetParticle("streak_di_lie_yi_ji")

        local lightStreak = BattleCls.CEffLightStreak.new()
        lightStreak:Init(node, cc.c3b(255, 103, 240), 0.3, 10, 500, 0, 0.2)
        lightStreak:Fly(self.streakFrom:GetPosSandbox(), 80, streakTo:GetPosSandbox(), 80, function()
            self:PlayHittedEffectsForTroop_(loc)

            DelayCallMgr.DelayCall(function()
                self:PlayActGroupOfOneTroop_(self.actGroupsOfHit[i])
            end, self.skillInfo.hitActDelaySinceEffect or 0)
    
            if nil ~= callback then callback() end
        end)
        
        self.streakFrom = streakTo
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for i = 1, #self.actGroupsOfHit do
        funcChain:PushFunc(RunHitOnce, i)
    end
    funcChain:Run(callback)
end

return PlayerDiLieYiJi