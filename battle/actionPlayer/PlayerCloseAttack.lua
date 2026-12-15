local PlayerCloseAttack = class("PlayerCloseAttack", BattleCls.CPlayerAttackBase)

function PlayerCloseAttack:DoRun_()
    BattleHelper.Trace("Close Attack")

    self:ControlRoundWithAct_()

    assert(iskindof(self.troopEntity, "EntityCloseTroop"))

    local function ChangeFormationType(callback)
        self.troopEntity:ChangeFormationType(BattleConstants.FormationType.ATTACK, true, callback)
    end

    local function ChargeAndCloseAttack(callback)
        self.troopEntity:ChargeAndCloseAttack(self.targetTroopEntity,
            function()
                self:ChangeSp_()
                self:RunBuffFriendsBySkillInfo_()
            end,

            function()
                self.targetTroopEntity:PlayHittedBySkill(self:GetHitEffects_(), BattleConstants.SkillType.ATTACK, self.hero:GetWorldPosSandbox())

                self:RunHit_()
            end,
            callback)
    end

    local function GoBack(callback)
        if self.crit then
            self.troopEntity:ChangeFormationType(BattleConstants.FormationType.NORMAL, true)
        end
        self.troopEntity:GoBack(callback)
    end

    local function RunLeftChildActsAndFinishSelf(callback)
        self:RunLeftChildActs_(BattleConstants.PlayActSequence.SYNC, {self.act.targetTroop})
        self:WaitAllChildActFinishedAndFinishSelf_(callback)
    end

    --------------------------------------------

    local funcChain = FuncChainMgr.GetFuncChain()

    if self.crit then
        funcChain:PushFunc(ChangeFormationType)
    end
    funcChain:PushFunc(ChargeAndCloseAttack)
    funcChain:PushFunc(function(callback) self:WaitHittedBack_(callback) end)

    if not self.troopEntity:GetData().dead then
        funcChain:PushFuncsCallbackLast({GoBack}, {RunLeftChildActsAndFinishSelf})     
    else
        funcChain:PushFunc(RunLeftChildActsAndFinishSelf) 
    end

    funcChain:Run()
end

function PlayerCloseAttack:GetHitEffects_()
    local hitEffects = nil

    local accumulated = false
    for _, buff in pairs(self.troopEntity:GetData().buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if BattleConstants.BuffCmdStatusType.ACCUMULATE == buffCmd.status then
                accumulated = true
                break
            end
        end
        if accumulated then break end
    end

    if accumulated then
        hitEffects = self.skillInfo.hitEffectsAcculumated
    
    else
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
    end

    return hitEffects
end

return PlayerCloseAttack