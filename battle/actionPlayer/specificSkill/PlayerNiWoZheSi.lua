local PlayerNiWoZheSi = class("PlayerNiWoZheSi", BattleCls.CPlayerCommonSkill)

function PlayerNiWoZheSi:GenEnemyLocs_()
    self.enemyLocs = {self.act.targetTroop}

    return self.enemyLocs
end

function PlayerNiWoZheSi:OnInfoEvent_(eventName, params, callback)
    if "ATTACK_MAIN_TARGET" == eventName then
        self:AttackMainTarget_(callback)
    elseif "ATTACK_SUB_TARGETS" == eventName then
        self:AttackSubTargets_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerNiWoZheSi:AttackMainTarget_(callback)
    self:PlayHittedEffectsForTroop_(self.act.targetTroop, self.skillInfo.hittedMainTarget.hitEffects)

    assert(1 == #self.hitPlayers[self.act.targetTroop])
    local hitPlayer = self.hitPlayers[self.act.targetTroop][1]
    hitPlayer:SetMultiHit(self.skillInfo.hittedMainTarget.multiHitTotal)

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for i = 1, self.skillInfo.hittedMainTarget.multiHitTotal do
        table.insert(funcs, {function(callback)
            DelayCallMgr.DelayCall(function()
                hitPlayer:HitOnce(
                        callback, BattleHelper.GetPosByConfig(self.skillInfo.hittedMainTarget.attackerPos, self.side, self.act.targetTroop),
                        self.skillInfo.hittedMainTarget.hittedParams, self.skillInfo.hittedMainTarget.dieParams)
            end, self.skillInfo.hittedMainTarget.multiHitDelays[i])
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerNiWoZheSi:AttackSubTargets_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for loc, hitPlayers in pairs(self.hitPlayers) do
        if loc ~= self.act.targetTroop then
            table.insert(funcs, {function(callback)
                BattleStage.AddTroopUpModal(loc)
                self:PlayHittedEffectsForTroop_(loc, self.skillInfo.hittedSubTarget.hitEffects)

                assert(1 == #hitPlayers)
                local hitPlayer = hitPlayers[1]
                hitPlayer:SetMultiHit(self.skillInfo.hittedSubTarget.multiHitTotal)

                local funcChain = FuncChainMgr.GetFuncChain()
                local funcs = {}

                for i = 1, self.skillInfo.hittedSubTarget.multiHitTotal do
                    table.insert(funcs, {function(callback)
                        DelayCallMgr.DelayCall(function()
                            hitPlayer:HitOnce(
                                callback, BattleHelper.GetPosByConfig(self.skillInfo.hittedSubTarget.attackerPos, self.side, loc),
                                self.skillInfo.hittedSubTarget.hittedParams, self.skillInfo.hittedSubTarget.dieParams)
                        end, self.skillInfo.hittedSubTarget.multiHitDelays[i])
                    end})
                end

                funcChain:PushFuncsCallbackLast(unpack(funcs))
                funcChain:Run(callback)
            end})
        end
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

return PlayerNiWoZheSi
