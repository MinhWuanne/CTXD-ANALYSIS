local PlayerLongHuangTianJiangStoryExecute = class("PlayerLongHuangTianJiangStoryExecute", BattleCls.CPlayerCommonSkill)

function PlayerLongHuangTianJiangStoryExecute:SetSkillInfo_()
    BattleCls.CPlayerCommonSkill.SetSkillInfo_(self)

    self.skillInfo = self.skillInfo.executeVersion

    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId
end

function PlayerLongHuangTianJiangStoryExecute:Prepare_(callback)
    BattleScheduler.GenerateTroopSoloPoses()

    local targetHeroProxy = class("targetHeroProxy", BattleCls.CAvatarProxy)

    function targetHeroProxy:PlayHitted(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
        self.avatar.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.HITTED, attackerPos, 0.2, BattleConstants.HittedAnimation.BACK, {backDist = 30}, onHitFinishedFunc, ...)
        return true
    end

    function targetHeroProxy:PlayDie(...)
        self.avatar:SetProxy(nil)
        return false
    end

    self.targetHero:SetProxy(targetHeroProxy.new())

    local showTextNodeOnHero = self.targetTroopDisplay.showTextNodeOnHero
    self.targetTroopDisplay.showTextNodeOnHero = true

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({function(callback)
        self:DoSoloFormation_(callback)
    end}, {BattleCls.CPlayerCommonSkill.Prepare_, self})
    funcChain:Run(callback)
end

function PlayerLongHuangTianJiangStoryExecute:Finish_(callback)
    local function OnTargetTroopDead()
        self.targetTroopDisplay.showTextNodeOnHero = showTextNodeOnHero

        local funcChain = FuncChainMgr.GetFuncChain()
        funcChain:PushFuncsCallbackLast({function(callback)
            self:RestoreFormation_(callback)
        end}, {BattleCls.CPlayerCommonSkill.Finish_, self})
        funcChain:Run(callback)
    end

    if self.targetTroopEntity:GetData().dead then
        OnTargetTroopDead()
    else
        self.targetTroopEntity:AddEventListener(BattleConstants.EventType.TROOP_DIE, OnTargetTroopDead)
    end
end

function PlayerLongHuangTianJiangStoryExecute:DoSoloFormation_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    
    local funcs = {}
    for _, troop in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
        table.insert(funcs, {BattleCls.CEntityTroop.WatchSolo, troop})
    end
    
    table.insert(funcs, {function(callback)
        self.troopDisplay:AvatarOutOfFormation(self.hero, true)
        self.hero:SetPosSandbox(BattleHelper.GetPosByConfig(self.skillInfo.heroPos, self.side))
        if nil ~= callback then callback() end
    end})

    table.insert(funcs, {function(callback)
        self.targetTroopDisplay:AvatarOutOfFormation(self.targetHero, true)
        self.targetHero:PlayMove(BattleHelper.GetPosByConfig(self.skillInfo.targetHeroPos, self.side), 0.1, nil, nil, false, false, callback)
    end})
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerLongHuangTianJiangStoryExecute:RestoreFormation_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    
    local funcs = {}
    for _, troop in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
        if troop ~= self.targetTroopEntity then
            table.insert(funcs, {BattleCls.CEntityTroop.FinishWatchSolo, troop})
        end
    end

    table.insert(funcs, {BattleCls.CEntityTroop.HeroGoBackToTroop, self.troopEntity})

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

return PlayerLongHuangTianJiangStoryExecute