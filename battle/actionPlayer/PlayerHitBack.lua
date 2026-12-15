local PlayerHitBack = class("PlayerHitBack", BattleCls.CPlayerAbstractSkill)

function PlayerHitBack:DoRun_()
    BattleHelper.Trace("Hit Back")

    self:ControlRoundWithAct_()

    assert(iskindof(self.troopEntity, "EntityCloseTroop"))

    --------------------------------------------

    local function ChargeAndCloseAttack(callback)
        self.troopEntity:ChargeAndCloseAttack(self.targetTroopEntity, nil,
            function()
                local hitEffects = nil
                local function IsHurt(act)
                    return BattleConstants.ActType.HURT == act.type
                        and self.act.targetTroop == act.srcTroop
                        and false == act.started
                end
                local acts = self.act:SearchActChildren(IsHurt)
                if nil == acts[1] or acts[1].extraDamage <= 0 then
                    hitEffects = self.skillInfo.hitEffects
                else
                    hitEffects = self.skillInfo.hitEffectsExtraDamage
                end

                self.targetTroopEntity:PlayHittedBySkill(hitEffects, BattleConstants.SkillType.HIT_BACK, self.hero:GetWorldPosSandbox())

                self:RunChildActsOfTroop_(self.act.targetTroop)
            end,
            callback)
    end

    local function GoBack(callback)
        self.troopEntity:GoBack(callback)
    end

    local function RunLeftChildActsAndFinishSelf(callback)
        self:RunLeftChildActs_(BattleConstants.PlayActSequence.SYNC, {self.act.targetTroop})
        self:WaitAllChildActFinishedAndFinishSelf_(callback)
    end

    --------------------------------------------

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(ChargeAndCloseAttack)
    funcChain:PushFuncsCallbackLast({GoBack}, {RunLeftChildActsAndFinishSelf})     

    funcChain:Run()
end

return PlayerHitBack