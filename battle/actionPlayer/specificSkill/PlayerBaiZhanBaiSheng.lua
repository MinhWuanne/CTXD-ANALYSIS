local PlayerBaiZhanBaiSheng = class("PlayerBaiZhanBaiSheng", BattleCls.CPlayerCommonSkill)

function PlayerBaiZhanBaiSheng:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerBaiZhanBaiSheng:OnInfoEvent_(eventName, params, callback)
    if "RLEASE_DRAGON" == eventName then
        self:ReleaseDragon_(callback) 
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerBaiZhanBaiSheng:ReleaseDragon_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(BattleCls.CPlayerBaiZhanBaiSheng.HideHero_, self)
    funcChain:PushDelay(1)
    funcChain:PushFunc(BattleCls.CPlayerQiJinQiChu.RunHits_, self)
    funcChain:PushDelay(1.2)

    funcChain:PushDelay(1.2)
    funcChain:PushFunc(BattleCls.CPlayerBaiZhanBaiSheng.ShowHero_, self)
    funcChain:Run(callback)

    local dragon_config = self.skillInfo.dragon[self.side]

    if BattleHelper.IsMacroBattleType(BattleScheduler.battle.type) then
        dragon_config = self.skillInfo.dragon_macro[self.side]
    end
    
    for i=1,#dragon_config.upper do
        local config = dragon_config.upper[i]
        self:ShowDragon(config)
    end
    for i=1,#dragon_config.lower do
        local config = dragon_config.lower[i]
        self:ShowDragonHitEffects(config)
    end
    -- self.hero:PlayEffectsByConfig(self.skillInfo.dragon, self.side, self.act.targetTroop)
end

function PlayerBaiZhanBaiSheng:ShowDragon( config )
    DelayCallMgr.DelayCall(function ( ... )
        local node = BattleHelper.CreateNodeByConfig(config, false,self.side)
        BattleStage.AddNodeToSky(node, true)
        BattleHelper.PlayNodeCreatedByConfig(node, nil, nil, function()
            BattleStage.RemoveNodeFromSky(node, true)
        end)
    end,config.delay)
end

function PlayerBaiZhanBaiSheng:ShowDragonHitEffects( config )
    DelayCallMgr.DelayCall(function ( ... )
        local node = BattleHelper.CreateNodeByConfig(config, false,self.side)
        BattleStage.AddNodeToUnitLayer(node, true)
        BattleHelper.PlayNodeCreatedByConfig(node, nil, nil, function()
            BattleStage.RemoveNodeFromUnitLayer(node, true)
        end)
    end,config.delay)
end

function PlayerBaiZhanBaiSheng:HideHero_(callback)
    self.hero:FadeOut(0.2, callback)
    -- self.hero:PlayEffectsByConfig(self.skillInfo.dirt, self.side, self.act.targetTroop)
end

function PlayerBaiZhanBaiSheng:RunHits_(callback)
    local function RunHitOnce(callback)
        local function Call( ... )
            if nil ~= callback then
                DelayCallMgr.DelayCall(callback, 0.3)
            end
        end
        self:RunNextHitActGroup_(Call)
        
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for _, actGroup in pairs(self.actGroupsOfHit) do
        funcChain:PushFunc(RunHitOnce)
    end
    funcChain:Run(callback)
end

function PlayerBaiZhanBaiSheng:ShowHero_(callback)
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
        self.hero:RunAction(fadeTo, {BattleConstants.WolfActionType.ALPHA}, callback)
    end)
end

return PlayerBaiZhanBaiSheng