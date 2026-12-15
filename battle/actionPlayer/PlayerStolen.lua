local PlayerStolen = class("PlayerStolen", BattleCls.CPlayerBase)

function PlayerStolen:Run(act)
    assert(iskindof(act, "ActStolen"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerStolen:DoRun_()
    self:PlayStolen_(function()
        self:RunLeftChildActs_(BattleConstants.PlayActSequence.SYNC)
        self:WaitAllChildActFinishedAndFinishSelf_()
    end)
end

function PlayerStolen:PlayStolen_(callback)
    BattleStage.AddTroopUpModal(self.act.thiefTroop)
    
    local stolenTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    local thiefTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.thiefTroop)

    local stealEffectConfig = BuffEffectTable.steal[self.act.attrName] or BuffEffectTable.steal[BattleConstants.StealType.ATT]

    local durationMin = 99999
    local duration
    local lightStreakNum = 20
    for i = 1, lightStreakNum do
        local lightStreak = BattleCls.CEffLightStreak.new()
        lightStreak:Init(nil, stealEffectConfig.streak.color, 0.1, 15, 650, 0.05, 0.1, math.random() * (-0.3), 0.5)
        
        local posFrom = stolenTroopEntity:GetPosSandbox(cc.p(math.random(-50, 50), math.random(-50, 50)))
        posFrom = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posFrom, BattleConfig.Troop.TROOP_HEIGHT))
        
        local posTo = thiefTroopEntity:GetPosSandbox(cc.p(math.random(-40, 40), math.random(-40, 40)))
        posTo = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posTo, BattleConfig.Troop.TROOP_HEIGHT))
        
        duration = lightStreak:FlyWithPosPerspective(posFrom, posTo)
        if duration < durationMin then
            durationMin = duration
        end
    end

    DelayCallMgr.DelayCall(function()
        thiefTroopEntity:GetDisplay():PlayEffectsForPartsByConfig(stealEffectConfig.thief, BattleConstants.TROOP_LOC_NONE, nil, callback)
    end, durationMin)
end

return PlayerStolen