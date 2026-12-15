local PlayerPoSuiXuKong = class("PlayerPoSuiXuKong", BattleCls.CPlayerCommonSkill)

function PlayerPoSuiXuKong:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["absorbed"] = false
    self.stepConditions["attacked"] = false
end

function PlayerPoSuiXuKong:OnInfoEvent_(eventName, params, callback)
    if "ABSORB" == eventName then
        self:Absorb_(BattleHelper.GetPosByConfig(params.pos, self.side, BattleHelper.CalcEnemyTargetLoc(self.act.targetSelectType, self.enemyLocs)), function()
            self.stepConditions["absorbed"] = true
            if nil ~= callback then callback() end
        end)

    elseif "ATTACK" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:Attack_(function()
                self.stepConditions["attacked"] = true
                if nil ~= callback then callback() end
            end)
        end, {"absorbed"})

    elseif "ULTIMATE_ATTACK" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:UltimateAttack_(callback)
        end, {"attacked"})

    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerPoSuiXuKong:Absorb_(pos, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for _, loc in pairs(self.enemyLocs) do
        local dispTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc):GetDisplay()
        dispTroop:AvatarOutOfFormation(dispTroop:GetHero(), true)
        table.insert(funcs, {function(callback)
            dispTroop:GetHero():MoveInSandbox(cc.p(pos.x + math.random(-10, 10), pos.y + math.random(-10, 10)), 0.75, "DoEaseIn", {2}, callback)
        end})
            
        for _, soldier in pairs(dispTroop:GetSoldiers()) do
            table.insert(funcs, {function(callback)
                DelayCallMgr.DelayCall(function()
                    dispTroop:AvatarOutOfFormation(soldier, true)
                    soldier:MoveInSandbox(cc.p(pos.x + math.random(-10, 10), pos.y + math.random(-10, 10)), 0.75, "DoEaseIn", {2}, callback)
                end, 0.1 + math.random() * 0.3)
            end})
        end

    end
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))

    funcChain:Run(function()
        for _, loc in pairs(self.enemyLocs) do
            BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc):SetPosSandbox(pos)
        end

        if nil ~= callback then callback() end
    end)
end

function PlayerPoSuiXuKong:Attack_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for i = 1, self.skillInfo.multiHitTotal - 1 do
        table.insert(funcs, {function(callback)
            DelayCallMgr.DelayCall(function()
                self:RunSpecificHitForHitPlayersOfRunning_("hitted1", callback)
            end, i * 0.1)
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerPoSuiXuKong:UltimateAttack_(callback)
    local entityTroop, dispTroop, originalPoses
    for _, loc in pairs(self.enemyLocs) do
        entityTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)
        dispTroop = entityTroop:GetDisplay()

        dispTroop:AvatarInFormation(dispTroop:GetHero())
        for _, soldier in pairs(dispTroop:GetSoldiers()) do
            dispTroop:AvatarInFormation(soldier)
        end

        entityTroop:MoveInSandbox(BattleConfig.GetTroopPos(loc), 0.2)
    end

    self:RunSpecificHitForHitPlayersOfRunning_("hitted2", callback)

    for _, loc in pairs(self.enemyLocs) do
        if BattleConstants.ActType.HURT ~= self.actGroupsOfEnemies[loc].acts[1].type then
            entityTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)
            dispTroop = entityTroop:GetDisplay()

            dispTroop:GetHero():PlayMove(dispTroop:GetAvatarPosInFormation(dispTroop:GetHero()), -1, nil, nil, true, false)
            for _, soldier in pairs(dispTroop:GetSoldiers()) do
                soldier:PlayMove(dispTroop:GetAvatarPosInFormation(soldier), -1, nil, nil, true, false)
            end
        end
    end
end

return PlayerPoSuiXuKong