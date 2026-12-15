local PlayerQiJinQiChu = class("PlayerQiJinQiChu", BattleCls.CPlayerCommonSkill)

function PlayerQiJinQiChu:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerQiJinQiChu:OnInfoEvent_(eventName, params, callback)
    if "START" == eventName then
        local funcChain = FuncChainMgr.GetFuncChain()

        funcChain:PushFunc(BattleCls.CPlayerQiJinQiChu.HideHero_, self)
        funcChain:PushFunc(BattleCls.CPlayerQiJinQiChu.RunHits_, self)
        funcChain:PushDelay(1.2)
        funcChain:PushFunc(BattleCls.CPlayerQiJinQiChu.ShowHero_, self)

        funcChain:Run(callback)
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerQiJinQiChu:HideHero_(callback)
    self.hero:FadeOut(0.2, callback)
    self.hero:PlayEffectsByConfig(self.skillInfo.dirt, self.side, self.act.targetTroop)
end

function PlayerQiJinQiChu:RunHits_(callback)
    local function RunHitOnce(callback)
        self:RunNextHitActGroup_()
        if nil ~= callback then
            DelayCallMgr.DelayCall(callback, 0.3)
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for _, actGroup in pairs(self.actGroupsOfHit) do
        funcChain:PushFunc(RunHitOnce)
    end
    funcChain:Run(callback)
end

function PlayerQiJinQiChu:ShowHero_(callback)
    if self.hero.dead then
        if nil ~= callback then callback() end
        return
    end

    self.hero:Show()

    local side = self.side
    if BattleConstants.Side.ATT == side then
        self.hero:SetDir(5)
    elseif BattleConstants.Side.DEF == side then
        self.hero:SetDir(1)
    end

    local fadeTo = wolf.DoFadeTo:Create(BattleHelper.GetDoActionDuration(0.2), 127)
    self.hero:RunAction(fadeTo, {BattleConstants.WolfActionType.ALPHA})

    self.hero:SetPosSandbox(cc.p(0, 0))
    local targetPos = self.troopDisplay:GetAvatarPosInFormation(self.hero)
    self.hero:MoveInSandbox(targetPos, 0.2, nil, nil, function()
        if BattleConstants.Side.ATT == side then
            self.hero:SetDir(1)
        elseif BattleConstants.Side.DEF == side then
            self.hero:SetDir(5)
        end

        fadeTo = wolf.DoFadeTo:Create(BattleHelper.GetDoActionDuration(0.2), 255)
        self.hero:RunAction(fadeTo, {BattleConstants.WolfActionType.ALPHA})
        self.hero:PlayEffectsByConfig(self.skillInfo.ghost, self.side, self.act.targetTroop, nil, nil, function()
            if nil ~= callback then callback() end
        end)
    end)
end

return PlayerQiJinQiChu