local PlayerFengChiDianChe = class("PlayerFengChiDianChe", BattleCls.CPlayerCommonSkill)

function PlayerFengChiDianChe:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["landed"] = false
end

function PlayerFengChiDianChe:OnSkillReleasing_(event)
    local eventName = event:GetData_object():GetEventName()

    if "JUMP_TO_ENEMY" == eventName then
        self:JumpToEnemy_(function()
            self.stepConditions["landed"] = true
        end)

    elseif "SHOOT_1" == eventName then
        self:Shoot_(1)
    elseif "SHOOT_2" == eventName then
        self:Shoot_(2)
    elseif "SHOOT_3" == eventName then
        self:Shoot_(3)

    elseif "JUMP_BACK" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:JumpBack_()
        end, {"landed"})

    elseif "SHOOT_4" == eventName then
        self:Shoot_(4)
    
    else
        BattleCls.CPlayerCommonSkill.OnSkillReleasing_(self, event)
    end
end

function PlayerFengChiDianChe:JumpToEnemy_(callback)
    local landPos = BattleConfig.GetTroopPos(self.act.targetTroop)
    local direction = cc.pNormalize(cc.pSub(landPos, self.hero:GetPosSandbox()))
    landPos = cc.pAdd(landPos, cc.pMul(direction, 150))

    local funcChain = FuncChainMgr.GetFuncChain()

    local DURATION_1 = 0.8
    local DURATION_2 = 1 - DURATION_1

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.hero:ChangeHeight(400, DURATION_1, "DoEaseOut", {2}, callback)
        end},
        {function(callback)
            self.hero:MoveInSandbox(BattleConfig.GetTroopPos(self.act.targetTroop), DURATION_1, "DoEaseOut", {3}, callback)
        end})
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.hero:ChangeHeight(0, DURATION_2, "DoEaseOut", {2}, callback)
        end},
        {function(callback)
            self.hero:MoveInSandbox(landPos, DURATION_2, "DoEaseOut", {3}, callback)
        end})

    funcChain:Run(callback)
end

function PlayerFengChiDianChe:JumpBack_(callback)
    local landPos = BattleConfig.GetTroopPos(self.act.targetTroop)
    local direction = cc.pNormalize(cc.pSub(landPos, self.hero:GetPosSandbox()))
    landPos = cc.pAdd(landPos, cc.pMul(direction, 320))

    local funcChain = FuncChainMgr.GetFuncChain()

    local DURATION_1 = 1
    local DURATION_2 = 1.65 - DURATION_1

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.hero:ChangeHeight(350, DURATION_1, "DoEaseOut", {2}, callback)
        end},
        {function(callback)
            self.hero:MoveInSandbox(BattleConfig.GetTroopPos(self.act.targetTroop), DURATION_1, "DoEaseOut", {3}, callback)
        end})
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.hero:ChangeHeight(0, DURATION_2, "DoEaseOut", {2}, callback)
        end},
        {function(callback)
            self.hero:MoveInSandbox(landPos, DURATION_2, "DoEaseOut", {3}, callback)
        end})

    funcChain:Run(callback)

    local mount = BattleHelper.CreateNodeByConfig(self.skillInfo.mount[self.side], false, self.side)
    BattleStage.AddNodeToUnitLayer(mount, true)
    mount:SetPosSandbox(self.hero:GetPosSandbox())
    BattleHelper.PlayNodeCreatedByConfig(mount)

    DURATION_1 = 0.6
    DURATION_2 = 1.2 - DURATION_1

    funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            mount:ChangeHeight(300, DURATION_1, "DoEaseOut", {2}, callback)
        end},
        {function(callback)
            mount:MoveInSandbox(cc.pMidpoint(self.hero:GetPosSandbox(), landPos), DURATION_1, nil, nil, callback)
        end})
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            mount:ChangeHeight(0, DURATION_2, "DoEaseOut", {2}, callback)
        end},
        {function(callback)
            mount:MoveInSandbox(landPos, DURATION_2, nil, nil, callback)
        end})

    funcChain:Run()

    local actionOverListener = self.hero.action:AddEventLuaMult(Evt.Evt_Core_Action_Over, function()
        self.hero.action:RemoveEventLuaMult(Evt.Evt_Core_Action_Over, actionOverListener)

        BattleStage.RemoveNodeFromUnitLayer(mount, true)
    end)
end

function PlayerFengChiDianChe:Shoot_(time, callback)
    local shoot
    if 1 == time then
        shoot = self.skillInfo.shoot1
    elseif 2 == time then
        shoot = self.skillInfo.shoot2
    elseif 3 == time then
        shoot = self.skillInfo.shoot3
    elseif 4 == time then
        shoot = self.skillInfo.shoot4
    end

    self.targetTroopDisplay:PlayEffectsForPartsByConfig(shoot, self.act.targetTroop, function(eventName, params, callback)
        self:OnInfoEvent_(eventName, params, callback)
    end, callback)
end

return PlayerFengChiDianChe