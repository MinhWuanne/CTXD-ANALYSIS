local PlayerRangeAttack = class("PlayerRangeAttack", BattleCls.CPlayerAttackBase)

function PlayerRangeAttack:DoRun_()
    BattleHelper.Trace("Range Attack")

    self:ControlRoundWithAct_()

    assert(iskindof(self.troopEntity, "EntityRangeTroop"))

    --------------------------------------------

    local function OnShooting()
        self:ChangeSp_()
        self:RunBuffFriendsBySkillInfo_()
    end

    local function OnHitting()
        self:RunHit_()
    end

    local function OnShotFinish()
        DelayCallMgr.DelayCall(function()
            if not self.troopEntity:GetData().dead then
                if self.crit then
                    self.troopEntity:ChangeFormationType(BattleConstants.FormationType.NORMAL, true)
                end
            end
            self:RunLeftChildActs_(BattleConstants.PlayActSequence.SYNC, {self.act.targetTroop})
            self:WaitAllChildActFinishedAndFinishSelf_()
        end, 0.2)
    end

    --------------------------------------------

    local funcChain = FuncChainMgr.GetFuncChain()

    if self.crit then
        funcChain:PushFunc(function(callback)
            self.troopEntity:ChangeFormationType(BattleConstants.FormationType.ATTACK, true, callback)
        end)
    end
    funcChain:Run(function()
        self.troopEntity:RangeAttack(self.act.targetTroop, OnShooting, OnShotFinish, OnHitting)
    end)
end

return PlayerRangeAttack