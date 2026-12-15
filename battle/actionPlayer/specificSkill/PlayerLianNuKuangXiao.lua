local PlayerLianNuKuangXiao = class("PlayerLianNuKuangXiao", BattleCls.CPlayerCommonSkill)

function PlayerLianNuKuangXiao:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerLianNuKuangXiao:OnInfoEvent_(eventName, params, callback)
    if "SHOOT" == eventName then
        local funcChain = FuncChainMgr.GetFuncChain()
        for i = 1, math.ceil(#self.actGroupsOfHit / 3) do
            funcChain:PushFunc(function(callback)
                self:ShootOnce_(i, callback)
            end)
        end
        funcChain:Run(callback)
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerLianNuKuangXiao:ShootOnce_(time, callback)
    self.hero:PlayCloseAttack(function(event)
        for i = (time - 1) * 3 + 1, (time * 3 > #self.actGroupsOfHit and #self.actGroupsOfHit or time * 3) do
            DelayCallMgr.DelayCall(function()
                self:ShootOneArrow_(i)
            end, math.mod(i, 3) * 0.2)
        end
    end, callback)
end

function PlayerLianNuKuangXiao:ShootOneArrow_(actGroupIdx)
    local actGroup = self.actGroupsOfHit[actGroupIdx]

    local isLastHit = true
    local combo = 0
    for i = actGroupIdx + 1, #self.actGroupsOfHit do
        if self.actGroupsOfHit[i].actBatches[1].srcTroop == actGroup.actBatches[1].srcTroop then
            isLastHit = false
        end
    end
    if isLastHit then
        for i = 1, actGroupIdx do
            if self.actGroupsOfHit[i].actBatches[1].srcTroop == actGroup.actBatches[1].srcTroop then
                combo = combo + 1
            end
        end
    end

    local arrow = BattleCls.CEffHugeArrow.new()
    arrow:Init()
    
    arrow.speed = 2000
    arrow.paraRate = 0.2
    
    local targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(actGroup.actBatches[1].srcTroop)
    arrow:Fly(self.hero:GetWorldPosSandbox(), 100, targetTroop:GetDisplay():GetWorldPosSandbox(), BattleConfig.Troop.TROOP_HEIGHT + 40, function()
        self:PlayActGroupOfOneTroop_(actGroup)
        if isLastHit then
            local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.COMBO)
            textNode:Show(targetTroop:GetDisplay():GetShowTextPos(), combo, 1, nil, nil)
        end
    end)
end

return PlayerLianNuKuangXiao
