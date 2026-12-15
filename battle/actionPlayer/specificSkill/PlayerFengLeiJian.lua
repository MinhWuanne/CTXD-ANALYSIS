local PlayerFengLeiJian = class("PlayerFengLeiJian", BattleCls.CPlayerCommonSkill)

function PlayerFengLeiJian:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerFengLeiJian:OnInfoEvent_(eventName, params, callback)
    if "SHOOT" == eventName then
        self.hero:GetAvatarNode():SetUpdateTimer(2)
        local funcChain = FuncChainMgr.GetFuncChain()
        for i = 1, #self.actGroupsOfHit do
            funcChain:PushFunc(function(callback)
                self:ShootOnce_(i, callback)
            end)
        end
        funcChain:Run(function()
            self.hero:GetAvatarNode():SetUpdateTimer(1)
            if nil ~= callback then callback() end
        end)
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerFengLeiJian:ShootOnce_(time, callback)
    self.hero:PlayCloseAttack(function(event)
        self:ShootOneArrow_(time)
    end, callback)
end

function PlayerFengLeiJian:ShootOneArrow_(actGroupIdx)
    local actGroup = self.actGroupsOfHit[actGroupIdx]

    local arrow = BattleCls.CEffBlueArrow.new()
    arrow:Init()
    
    local targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(actGroup.actBatches[1].srcTroop)
    arrow:Fly(
        self.hero:GetWorldPosSandbox(), 100,
        cc.pAdd(targetTroop:GetDisplay():GetWorldPosSandbox(), cc.p(math.random(-50, 50), math.random(-50, 50))), BattleConfig.Troop.TROOP_HEIGHT + 40,
        function()
            self:PlayActGroupOfOneTroop_(actGroup)
        end)
end

return PlayerFengLeiJian
