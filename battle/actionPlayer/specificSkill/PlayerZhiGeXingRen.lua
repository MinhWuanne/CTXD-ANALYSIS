local PlayerZhiGeXingRen = class("PlayerZhiGeXingRen", BattleCls.CPlayerCommonSkill)

function PlayerZhiGeXingRen:DoRun_()
    self.swordBuffCmds = {}
    self.swordLocs = {}

    local troopEntity, hasSword, buffCmd
    local flag
    for _, loc in pairs(BattleConfig.GetLocsOfSide(self.side)) do
        troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
        flag = false

        if nil ~= troopEntity and not troopEntity:GetData().dead then
            hasSword, buffCmd = troopEntity:GetData():HasBuffStatus(BattleConstants.BuffCmdStatusType.SWORD_MALE)
            if hasSword then
                table.insert(self.swordBuffCmds, buffCmd)
                flag = true
            end
            hasSword, buffCmd = troopEntity:GetData():HasBuffStatus(BattleConstants.BuffCmdStatusType.SWORD_FEMALE)
            if hasSword then
                table.insert(self.swordBuffCmds, buffCmd)
                flag = true
            end
            if flag then
                table.insert(self.swordLocs, loc)
            end
        end
    end

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerZhiGeXingRen:ShowModal_(callback)
    local troopsLocUpModal = table.mergeArray(table.mergeArray(table.copy(self.friendLocs), self.swordLocs), {self.act.srcTroop})
    BattleStage.ShowModal(troopsLocUpModal,callback)
end

function PlayerZhiGeXingRen:OnInfoEvent_(eventName, params, callback)
    if "SWORDS_ATTACK" == eventName then
        self:SwordsAttack_(callback)
    elseif "HERO_ATTACK" == eventName then
        self:HeroAttack_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerZhiGeXingRen:SwordsAttack_(callback)
    assert(#self.hitPlayers[self.act.targetTroop] - 1 <= #self.swordBuffCmds)

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for i = 1, #self.swordBuffCmds do
        local swordBuffCmd = self.swordBuffCmds[i]        
        local hitPlayer = self.hitPlayers[self.act.targetTroop][i + 1]
        local attackerPos = BattleMgrCur:GetTroopMgr():GetTroopEntityByLoc(swordBuffCmd.buff.ownerLoc):GetPosSandbox()

        table.insert(funcs, {function(callback)
            local function OnAttacked()
                self:PlayHittedEffectsForTroop_(self.act.targetTroop, self.skillInfo.hittedBySword.hitEffects)
                if nil ~= hitPlayer then
                    hitPlayer:HitOnce(callback, attackerPos, self.skillInfo.hittedBySword.hittedParams, self.skillInfo.hittedBySword.dieParams)
                else
                    if nil ~= callback then callback() end
                end
            end

            if nil ~= swordBuffCmd.player then
                swordBuffCmd.player:Attack(self.targetTroopEntity, function()
                    OnAttacked()
                end)
            else
                OnAttacked()
            end
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerZhiGeXingRen:HeroAttack_(callback)
    self:PlayHittedEffectsForTroop_(self.act.targetTroop, self.skillInfo.hittedByHero.hitEffects)
    self.hitPlayers[self.act.targetTroop][1]:HitOnce(
            callback, BattleHelper.GetPosByConfig(self.skillInfo.hittedByHero.attackerPos, self.side, self.act.targetTroop),
            self.skillInfo.hittedByHero.hittedParams, self.skillInfo.hittedByHero.dieParams)
end

return PlayerZhiGeXingRen