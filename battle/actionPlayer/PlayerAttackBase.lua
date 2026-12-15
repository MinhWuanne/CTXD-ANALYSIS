-- may be hitted back, be affected by the debuff of chaos
local PlayerAttackBase = class("PlayerCloseAtt", BattleCls.CPlayerAbstractSkill)

function PlayerAttackBase:Run(act)
    self.act = act

    local function IsHitAct(act)
        return
            (BattleConstants.ActType.HURT == act.type or
                BattleConstants.ActType.MISS == act.type or
                BattleConstants.ActType.DODGE == act.type or
                BattleConstants.ActType.EVADE == act.type) and
            self.act.targetTroop == act.srcTroop
    end
    self.hitAct = self.act:SearchActChildren(IsHitAct)[1]
    self.crit = (BattleConstants.ActType.HURT == self.hitAct.type and self.hitAct.crit)

    local function IshitBackAct(act)
        return BattleConstants.ActType.HIT_BACK == act.type
            and self.act.targetTroop == act.srcTroop
            and false == act.started
    end

    self.hitBackAct = self.act:SearchActTree(IshitBackAct)[1]

    BattleCls.CPlayerAbstractSkill.Run(self, act)
end

function PlayerAttackBase:ClassifyChildActsByTroop_()
    BattleCls.CPlayerAbstractSkill.ClassifyChildActsByTroop_(self)

    self.inChaos = BattleConfig.GetSide(self.act.targetTroop) == BattleConfig.GetSide(self.act.srcTroop)
    if self.inChaos then
        assert(nil == self.actGroupsOfEnemies[self.act.targetTroop])
        self.actGroupsOfEnemies[self.act.targetTroop] = self.actGroupsOfFriends[self.act.targetTroop]
        self.actGroupsOfFriends[self.act.targetTroop] = nil
    end
end

function PlayerAttackBase:RunChildActsOfTroop_(loc, allActsStartedCallback)
    local actGroups
    if loc == self.act.targetTroop and self.inChaos then
        actGroups = self.actGroupsOfEnemies
    else
        if self.side == BattleConfig.GetSide(loc) then
            actGroups = self.actGroupsOfFriends
        else
            actGroups = self.actGroupsOfEnemies
        end
    end

    if nil ~= actGroups[loc] and false == actGroups[loc].played then
        self:PlayActGroupOfOneTroop_(actGroups[loc], allActsStartedCallback)
    else
        if nil ~= allActsStartedCallback then allActsStartedCallback() end
    end
end

function PlayerAttackBase:RunHit_()
    if nil == self.hitBackAct or self.hitBackAct.finished then
        self:RunChildActsOfTroop_(self.act.targetTroop)
    
    else
        self:PlayChildAct_(self.hitAct)
        local function OnHitbackFinished(act)
            act:RemoveEventListener(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED, OnHitbackFinished)
            self:RunChildActsOfTroop_(self.act.targetTroop)
        end
        self.hitBackAct:AddEventListener(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED, OnHitbackFinished)
    end
end

function PlayerAttackBase:WaitHittedBack_(callback)
    if nil == self.hitBackAct or self.hitBackAct.finished then
        if nil ~= callback then callback() end
    
    else
        local function OnHitbackFinished(act)
            act:RemoveEventListener(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED, OnHitbackFinished)
            if nil ~= callback then callback() end
        end

        self.hitBackAct:AddEventListener(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED, OnHitbackFinished)
    end
end

return PlayerAttackBase