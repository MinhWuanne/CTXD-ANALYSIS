local PlayerLinkSPTransfer = class("PlayerLinkSPTransfer", BattleCls.CPlayerBase)

function PlayerLinkSPTransfer:Run(act, srcAct)
    assert(iskindof(act, "ActLink"))
    
    assert(iskindof(act.parentAct, "ActSP"))

    BattleCls.CPlayerBase.Run(self, act, srcAct)
end

function PlayerLinkSPTransfer:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.troopMgr:GetTroopEntityByLoc(self.act.srcTroop)
    
    local function DoTransfer(act)
        local thiefTroopEntity = BattleMgrCur.troopMgr:GetTroopEntityByLoc(act.srcTroop)

        BattleStage.AddTroopUpModal(act.srcTroop)

        local stealEffectConfig = BuffEffectTable.steal[BattleConstants.StealType.SP]

        local durationMin = 99999
        local duration
        local lightStreakNum = 20
        for i = 1, lightStreakNum do
            local lightStreak = BattleCls.CEffLightStreak.new()
            lightStreak:Init(nil, stealEffectConfig.streak.color, 0.1, 15, 650, 0.05, 0.1, math.random() * (-0.3), 0.5)
        
            local posFrom = troopEntity:GetPosSandbox(cc.p(math.random(-50, 50), math.random(-50, 50)))
            posFrom = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posFrom, BattleConfig.Troop.TROOP_HEIGHT))
        
            local posTo = thiefTroopEntity:GetPosSandbox(cc.p(math.random(-40, 40), math.random(-40, 40)))
            posTo = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posTo, BattleConfig.Troop.TROOP_HEIGHT))
        
            duration = lightStreak:FlyWithPosPerspective(posFrom, posTo)
            if duration < durationMin then
                durationMin = duration
            end
        end

        DelayCallMgr.DelayCall(function()
            thiefTroopEntity:GetDisplay():PlayEffectsForPartsByConfig(stealEffectConfig.thief, BattleConstants.TROOP_LOC_NONE, nil, function()
                self:PlayChildAct_(act)
            end)
        end, durationMin)
    end
    
    for _, act in pairs(self.act.childActs) do
        assert(BattleConstants.ActType.SP == act.type)

        local linkingPlayer
        for _, player in pairs(troopEntity.buffLinkingPlayers) do
            if  player.buffCmd.buff.uId == self.act.uId and
                player.buffCmd.linking == self.act.linkType and
                -- player.buffCmd.to == act.srcTroop
                player.toTroopEntity == BattleMgrCur.troopMgr:GetTroopEntityByLoc(act.srcTroop)
            then
                linkingPlayer = player
                break
            end
        end

        if nil ~= linkingPlayer then
            local fromTroopEntity = nil
--          if linkingPlayer.buffCmd.to ~= self.linkTrunkLoc then
--              fromTroopEntity = BattleMgrCur.troopMgr:GetTroopEntityByLoc(self.linkTrunkLoc)
--          end
                    
            linkingPlayer:PlayLinking(function()
                DoTransfer(act)
            end, fromTroopEntity)

        else
            DoTransfer(act)
        end
    end

    self:WaitAllChildActFinishedAndFinishSelf_()
end

return PlayerLinkSPTransfer