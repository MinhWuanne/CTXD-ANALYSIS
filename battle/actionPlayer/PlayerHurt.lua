local PlayerHurt = class("PlayerHurt", BattleCls.CPlayerMultiHitSupported)

function PlayerHurt:Run(act, srcAct)
    assert(iskindof(act, "ActHurt"))

    BattleCls.CPlayerMultiHitSupported.Run(self, act, srcAct)
end

function PlayerHurt:InitAdditionalParams_(srcAct)
    self.srcAct = srcAct

    self.attackerPos = nil

    self.hittedParams = {}
    self.dieParams = {
        {animation = BattleConstants.DieAnimation.CHAOS, proportion = 1}
    }

    self.multiHitCritAt = nil

    self.damageType = BattleConstants.DamageType.OTHER

    if nil ~= srcAct then
        if nil ~= srcAct.player then
            local skillInfo = srcAct.player.skillInfo
            if nil ~= skillInfo then
                if nil ~= skillInfo.attackerPosAbsolute then
                    self.attackerPos = skillInfo.attackerPosAbsolute
                elseif nil ~= skillInfo.attackerPos then
                    self.attackerPos = BattleHelper.GetPosByConfig(skillInfo.attackerPos, BattleConfig.GetSide(srcAct.srcTroop), self.act.srcTroop)
                end
        
                self.hittedParams = skillInfo.hittedParams or self.hittedParams
                self.dieParams = skillInfo.dieParams or self.dieParams
                self.multiHitCritAt = skillInfo.multiHitCritAt
            end
        end

        if BattleConstants.ActType.SKILL == srcAct.type then
            if BattleConstants.SkillType.ULTIMATE == srcAct.skillType then
                self.damageType = BattleConstants.SkillType.ULTIMATE
            elseif BattleConstants.SkillType.ORDINARY == srcAct.skillType then
                self.damageType = BattleConstants.SkillType.ORDINARY
            elseif BattleConstants.SkillType.ATTACK == srcAct.skillType then
                self.damageType = BattleConstants.SkillType.ATTACK
            elseif BattleConstants.SkillType.BUFF == srcAct.skillType then
                self.damageType = BattleConstants.SkillType.BUFF
            elseif BattleConstants.SkillType.EIGHT_DIAGRAMS == srcAct.skillType then
                self.damageType = BattleConstants.SkillType.EIGHT_DIAGRAMS
            end
        elseif BattleConstants.ActType.ADD_BUFF == srcAct.type then
            self.damageType = BattleConstants.SkillType.BUFF
        end
    end

    self.damages, self.extraDamages, self.reduceDamages = self.act:GenerateMulitDamage(self.multiHitTotal, self.multiHitCritAt)

    BattleCls.CPlayerMultiHitSupported.InitAdditionalParams_(self, srcAct)

    --------------------------------------------------------------------

    local function IsDamageTransferAct(act)
        if not act.started then
            if BattleConstants.ActType.LINK == act.type and act.srcTroop == self.act.srcTroop then
                return true
            end

            if BattleConstants.ActType.SKILL == act.type and BattleConstants.SkillType.TRIGGER == act.skillType then
                if  BattleConstants.SkillId.BAI_HU_HU_SHEN == act.skillId or
                    BattleConstants.SkillId.YU_XI_HU_SHEN == act.skillId or
                    BattleConstants.SkillId.REN_ZHE_WU_DI == act.skillId or
                    BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE == act.skillId
                then
                    return true
                end
            end
        end
    end

    self.damageTransferActs = self.act:SearchActChildren(IsDamageTransferAct)
    self.damageTransferPlayers = {}
    self:PlayChildActs_(self.damageTransferActs)
end

function PlayerHurt:OnActRun_(act, player)
    BattleCls.CPlayerBase.OnActRun_(self, act, player)

    if false ~= table.indexof(self.damageTransferActs, act) then
        self.damageTransferPlayers[act] = player
        player:SetMultiHit(self.multiHitTotal, self.multiHitCritAt)
    end
end

function PlayerHurt:SetMultiHit(multiHitTotal, multiHitCritAt)
    BattleCls.CPlayerMultiHitSupported.SetMultiHit(self, multiHitTotal)
    self.multiHitCritAt = multiHitCritAt
    
    self.damages, self.extraDamages, self.reduceDamages = self.act:GenerateMulitDamage(self.multiHitTotal, self.multiHitCritAt)

    --------------------------------------------------------------------

    for act, bridgePlayer in pairs(self.damageTransferPlayers) do
        bridgePlayer:SetMultiHit(multiHitTotal, multiHitCritAt)
    end
end

function PlayerHurt:HitOnce(callback, attackerPos, hittedParams, dieParams)
    self.curAttackerPos = attackerPos or self.attackerPos
    if nil == self.curAttackerPos and nil ~= self.srcAct and nil ~= self.srcAct.srcTroop then
        self.attackerPos = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.srcAct.srcTroop):GetDisplay():GetHero():GetWorldPosSandbox()
    end

    self.curHittedParams = hittedParams
    self.curDieParams = dieParams

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    table.insert(funcs, {BattleCls.CPlayerMultiHitSupported.HitOnce, self})

    --------------------------------------------------------------------

    for act, bridgePlayer in pairs(self.damageTransferPlayers) do
        table.insert(funcs, {function(callback)
            bridgePlayer:HitOnce(callback)
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerHurt:DoHitOnce_(callback)
    if self.multiHitCur == self.multiHitTotal and 1 == self.multiHitTotal then
        local funcChain = FuncChainMgr.GetFuncChain()
        local funcs = {}
        
        if self.reduceDamages[1] then
            table.insert(funcs, {function(callback)
                self:ReduceDamage_(1, callback)
            end})
        end
        if self.damages[1] then
            table.insert(funcs, {function(callback)
                self:Hurt_(1, callback)
            end}) 
        end
        
        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
   
    else
        if self.multiHitCur <= #self.reduceDamages then
            self:ReduceDamage_(self.multiHitCur, callback)
        elseif self.multiHitCur - #self.reduceDamages <= #self.damages then
            self:Hurt_(self.multiHitCur - #self.reduceDamages, callback)
        else
            if nil ~= callback then callback() end
        end
    end
end

function PlayerHurt:Hurt_(idx, callback)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    
    local crit = false
    if nil == self.multiHitCritAt or self.multiHitCur == self.multiHitCritAt then
        crit = self.act.crit
    end

    if idx == #self.damages then
        local dieAct = nil
        local actsOfDelayDie = {}
        local fadeDie = false

        for _, childAct in pairs(self.act.childActs) do
            if  BattleConstants.ActType.DIE == childAct.type and
                self.act.srcTroop == childAct.srcTroop and
                not childAct.started
            then
                dieAct = childAct

            elseif  BattleConstants.ActType.SKILL == childAct.type and
                    BattleConstants.SkillType.TRIGGER == childAct.skillType and
                    not childAct.started
            then
                table.insert(actsOfDelayDie, childAct)

                if BattleConstants.SkillId.NIE_PAN == childAct.skillId or BattleConstants.SkillId.REVIVE == childAct.skillId then
                    fadeDie = true
                end
            
            elseif  BattleConstants.ActType.SP == childAct.type and
                    not childAct.started
            then
                if #childAct.childActs > 0 then
                    table.insert(actsOfDelayDie, childAct)
                end
            end
        end

        if (nil ~= dieAct and nil == next(actsOfDelayDie)) or fadeDie then
            if not fadeDie then
                if nil ~= callback then
                    dieAct:AddEventListener(BattleConstants.EventType.ACT_FINISHED, callback)
                end

                self:PlayChildAct_(dieAct,
                    self.damages[idx], crit, self.extraDamages[idx],
                    self.act.specialEffects,
                    self.curAttackerPos or self.attackerPos,
                    self.curDieParams or self.dieParams)
            
            else
                troopEntity:Die(
                    self.damages[idx], crit, self.extraDamages[idx],
                    self.act.specialEffects,
                    self.curAttackerPos or self.attackerPos,
                    self.curDieParams or self.dieParams,
                    false, nil, callback)
            end
        
        else
            troopEntity:Hurt(
                self.damages[idx], crit, self.extraDamages[idx],
                self.act.specialEffects,
                self.curAttackerPos or self.attackerPos,
                self.curHittedParams or self.hittedParams,
                self.curDieParams or self.dieParams, callback)
        end
    
    else
        troopEntity:Hurt(
            self.damages[idx], crit, self.extraDamages[idx],
            self.act.specialEffects,
            self.curAttackerPos or self.attackerPos,
            self.curHittedParams or self.hittedParams,
            self.curDieParams or self.dieParams, callback)
    end
end

function PlayerHurt:ReduceDamage_(idx, callback)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    if idx == #self.reduceDamages then
        local function IsShielderBreakAct(act)
            if BattleConstants.ActType.REMOVE_BUFF == act.type and act.srcTroop == self.act.srcTroop and not act.started then
                local buff = troopEntity:GetData():GetBuff(act.uId)
                for _, buffCmd in pairs(buff.buffCmds) do
                    if  BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == buffCmd.status or
                        BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC == buffCmd.status
                    then
                        return true
                    end
                end
            end

            return false
        end

        local actsShielderBreak = self.act:SearchActChildren(IsShielderBreakAct)
        
        if nil ~= next(actsShielderBreak) then
            local funcChain = FuncChainMgr.GetFuncChain()
            funcChain:PushFuncsCallbackLast(
                {function(callback)
                    troopEntity:ReduceDamage(
                        self.reduceDamages[idx],
                        self.damageType,
                        1 == self.multiHitCur,
                        self.act.specialEffects,
                        function(buffCmd)
                            return  BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == buffCmd.status or
                                    BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC == buffCmd.status
                        end,
                        callback)
                end},
                {function(callback)
                    self:PlayChildActs_(actsShielderBreak, callback)
                end})
            funcChain:Run(callback)
        
        else
            troopEntity:ReduceDamage(
                self.reduceDamages[idx],
                self.damageType,
                1 == self.multiHitCur,
                self.act.specialEffects,
                nil,
                callback)
        end

    else
        troopEntity:ReduceDamage(
            self.reduceDamages[idx],
            self.damageType,
            1 == self.multiHitCur,
            self.act.specialEffects,
            nil,
            callback)
    end
end

return PlayerHurt