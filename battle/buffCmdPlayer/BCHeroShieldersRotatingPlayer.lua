local BCHeroShieldersRotatingPlayer = class("BCHeroShieldersRotatingPlayer", BattleCls.CBCStatusPlayer)

function BCHeroShieldersRotatingPlayer:Play_(showText, num)
    assert(not self.played)

    self.hero = self.troopEntity:GetDisplay():GetHero()

    self.rotateNode = BattleCls.CBattlefieldDisplay.new()
    self.rotateNode:Init()

    self.hero:AddBoundEffectToUpper(self.rotateNode, false)
    
    self.shielders = {}
    self.shielderBreaks = {}

    self:UpdateSupplemented_(num, 0)

    if self.buffEffectsInfo.rotateShieldSelf then
        local from = BattleStage.CalcPosPerspective(BattleConfig.GetTroopPos(self.troopEntity:GetLoc()), self.buffEffectsInfo.shielderSingle.height or 0)
        local to = BattleStage.CalcPosPerspective(cc.pAdd(BattleConfig.GetTroopPos(self.troopEntity:GetLoc()), cc.p(0, -100)), self.buffEffectsInfo.shielderSingle.height or 0)
        self.rotateDeltaForCamera = - math.atan2(to.y - from.y, to.x - from.x) / math.pi * 180 + 180
    end

    BattleCls.CBCStatusPlayer.Play_(self, showText)
end

function BCHeroShieldersRotatingPlayer:FadeOut_(duration, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast({function(callback)
        for _, shielderInfo in pairs(self.shielders) do
            if "number" ~= type(shielderInfo.effect) then
                shielderInfo.effect:FadeOut(duration)
            else
                DelayCallMgr.CancelDelayCall(shielderInfo.effect)
                shielderInfo.effect = DelayCallMgr.DELAY_CALL_NONE
            end
        end

        if nil ~= callback then
            DelayCallMgr.DelayCall(callback, duration)
        end
    end},
    {function(callback)
        BattleCls.CBCStatusPlayer.FadeOut_(self, duration, callback)
    end})

    funcChain:Run(callback)
end

function BCHeroShieldersRotatingPlayer:Dispose()
    if self.played then
        for _, shielderInfo in pairs(self.shielders) do
            if "number" ~= type(shielderInfo.effect) then
                shielderInfo.effect:Dispose()
            else
                DelayCallMgr.CancelDelayCall(shielderInfo.effect)
            end

            shielderInfo.core:Dispose()
        end
        self.shielders = nil

        self.hero:RemoveBoundEffectFromUpper(self.rotateNode, true)
        self.rotateNode = nil

        self.rotateDeltaForCamera = nil

        self.hero = nil
    end

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCHeroShieldersRotatingPlayer:Update(delta)
    if self.played then
        local shielderInfo, rotate, scale
        for i = 1, #self.shielders do
            shielderInfo = self.shielders[i]
            if "number" ~= type(shielderInfo.effect) then
                shielderInfo.effect:SetPosSandbox(self.hero:PosSandboxWorld2Local(shielderInfo.core:GetWorldPosSandbox()))
                
                if self.buffEffectsInfo.rotateShieldSelf then
                    rotate = math.round(math.mod((360 - self.rotateNode:GetNodeSandbox():GetLocalRotate().x) + 360 + self.rotateDeltaForCamera, 360))
                    rotate = math.round(math.mod(rotate + (360 / #self.shielders * (i - 1)) + 360, 360))
                    scale = shielderInfo.effect:GetScaleSandbox().y
                    shielderInfo.effect:SetScaleSandbox(cc.p(- math.sin(rotate / 180 * math.pi) * scale, scale))
                end
            end
        end
    end

    BattleCls.CBCStatusPlayer.Update(self, delta)
end

function BCHeroShieldersRotatingPlayer:UpdateSupplemented_(num, duration)
    duration = duration or 0.4
    
    local originalNum = #self.shielders

    local shielderCore
    for i = originalNum + 1, num do
        shielderCore = BattleCls.CBattlefieldDisplay.new()
        shielderCore:Init(BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.NODE))
        self.rotateNode:AddChild(shielderCore)
        table.insert(self.shielders, {core = shielderCore})
    end

    self:ReArrangeShielderCores_(duration)

    local shielderEffect
    for i = originalNum + 1, num do
        self.shielders[i].effect = DelayCallMgr.DelayCall(function()
            shielderEffect = BattleHelper.CreateNodeByConfig(self.buffEffectsInfo.shielderSingle, false)
            self.hero:AddChild(shielderEffect)
            BattleHelper.PlayNodeCreatedByConfig(shielderEffect)

            shielderEffect:SetPosSandbox(self.hero:PosSandboxWorld2Local(self.shielders[i].core:GetWorldPosSandbox()))
            
            self.shielders[i].effect = shielderEffect
        end, (num - i) * 0.15 + DelayCallMgr.NEXT_FRAME)
    end
end

function BCHeroShieldersRotatingPlayer:UpdateConsumed_(num, duration)
    duration = duration or 0.2
    
    for i = #self.shielders, num + 1, -1 do
        local shielderInfo = self.shielders[i]
        shielderInfo.core:Dispose()

        self.shielders[i] = nil
        
        if "number" ~= type(shielderInfo.effect) then
            local targetPos
            if BattleConstants.Side.ATT == self.troopEntity:GetSide() then
                targetPos = cc.p(0, 120)
            elseif BattleConstants.Side.DEF == self.troopEntity:GetSide() then
                targetPos = cc.p(0, -120)
            end

            -- the buff player may be disposed when shielderBreakEffect plays
            local shielderBreakConfig = self.buffEffectsInfo.shielderSingleBreak
            local hero = self.hero

            if self.buffEffectsInfo.rotateShieldSelf then
                local scale = shielderInfo.effect:GetScaleSandbox().y
                local scaleAction = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(duration), scale, scale)
                shielderInfo.effect:RunAction(scaleAction, {BattleConstants.WolfActionType.SCALE})
            end

            shielderInfo.effect:MoveInSandbox(targetPos, duration, nil, nil, function()
                if nil ~= shielderBreakConfig then
                    shielderInfo.effect:Dispose()

                    if not hero.disposed then
                        local shielderBreakEffect = BattleHelper.CreateNodeByConfig(shielderBreakConfig, false)
                        hero:AddChild(shielderBreakEffect)
                        shielderBreakEffect:SetPosSandbox(targetPos)
                        BattleHelper.PlayNodeCreatedByConfig(shielderBreakEffect, nil, nil, function()
                            shielderBreakEffect:FadeOut(0.3, function()
                                shielderBreakEffect:Dispose()
                            end)
                        end)
                    end

                else
                    shielderInfo.effect:FadeOut(0.3, function()
                        shielderInfo.effect:Dispose()
                    end)
                end
            end)

        else
            DelayCallMgr.CancelDelayCall(shielderInfo.effect)
        end
    end

    self:ReArrangeShielderCores_(0.4)
end

function BCHeroShieldersRotatingPlayer:ReArrangeShielderCores_(duration)
    local shielderNum = #self.shielders
    
    if shielderNum > 0 then
        local radius, period

        for i = 1, #self.buffEffectsInfo.rotateParams do
            if shielderNum >= self.buffEffectsInfo.rotateParams[i].num then
                radius = self.buffEffectsInfo.rotateParams[i].radius
                period = self.buffEffectsInfo.rotateParams[i].period

                break
            end
        end

        local pos
        for i = 1, shielderNum do
            pos = cc.pMul(cc.p(math.cos(2 * math.pi / shielderNum * (i - 1)), math.sin(2 * math.pi / shielderNum * (i - 1))), radius)
            if duration > 0 then
                self.shielders[i].core:MoveInSandbox(pos, duration)
            else
                self.shielders[i].core:SetPosSandbox(pos)
            end
        end

        self.rotateNode:StopAllActions()
        local rotateAction = wolf.DoRotateBy:Create(period, 360)
        rotateAction = wolf.DoRepeatForever:Create(rotateAction)
        self.rotateNode:RunAction(rotateAction, {BattleConstants.WolfActionType.POS})

    else
        self.rotateNode:StopAllActions()
    end
end

return BCHeroShieldersRotatingPlayer

