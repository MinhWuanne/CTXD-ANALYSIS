local BCSealPlayer = class("BCSealPlayer", BattleCls.CBCStatusPlayer)

function BCSealPlayer:Init(troopEntity, buffCmd)
    BattleCls.CBCStatusPlayer.Init(self, troopEntity, buffCmd)

    self.uiNode = wolf.UnitUIMgr:CreateUITemplate("battle_seal_ui")
    self.uiNode:NotReleaseByParent()

    self.uiNode.progressSP = wolf.UnitUIMgr:GetUINode(self.uiNode, "sp/progress")

    self.ui = BattleCls.CBattlefieldDisplay.new()
    self.ui:Init(self.uiNode)
end

function BCSealPlayer:Dispose()
    BattleStage.RemoveTroopUI(self.ui)
    self.ui:Dispose()
    self.ui = nil

    self.uiNode = nil

    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    if self.played then
        self.seal = nil
    end

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCSealPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCStatusPlayer.Play_(self, showText)

    self.seal = nil
    if self.troopEntity:GetData().isSoldierTroop then
        self.seal = self.effectsOnTroop[BattleConstants.EffectLayer.UPPER][1]
    else
        self.seal = self.effectsOnHero[BattleConstants.EffectLayer.UPPER][1]
    end
    assert(nil ~= self.seal and "number" ~= type(self.seal))

    self.ui:SetScaleSandbox(0.7 / self.seal:GetScaleSandbox().x)
    self.ui:SetHeight(100)
    self.ui:SetAlpha(0)

    self.seal:AddChild(self.ui)
    BattleStage.AddTroopUI(self.ui)

    self.ui:Hide()

    self.uiNode.progressSP:SetMaxNum(self.buffCmd.spMax)
    self.uiNode.progressSP:SetCurNum(self.buffCmd.sp, true)
end

function BCSealPlayer:StealSP(callback)
    if self.played then
        local durationMin = 99999
        local duration
        local lightStreakNum = 20
        for i = 1, lightStreakNum do
            local lightStreak = BattleCls.CEffLightStreak.new()
            lightStreak:Init(nil, self.buffEffectsInfo.streak.color, 0.1, 15, 300, 0.05, 0.1, math.random() * (-0.3), 0.5)
        
            local posFrom = self.troopEntity:GetPosSandbox(cc.p(math.random(-50, 50), math.random(-50, 50)))
            posFrom = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posFrom, BattleConfig.Troop.TROOP_HEIGHT))
        
            local posTo = self.seal:GetWorldPosSandbox(cc.p(math.random(-20, 20), math.random(-20, 20)))
            posTo = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posTo, self.seal:GetWorldHeight()))
        
            duration = lightStreak:FlyWithPosPerspective(posFrom, posTo)
            if duration < durationMin then
                durationMin = duration
            end
        end

        DelayCallMgr.DelayCall(function()
            if self.played then -- not disposed
                self:UpdateSP_()
            end

            if nil ~= callback then callback() end
        end, durationMin)

    else
        if nil ~= callback then callback() end
    end
end

function BCSealPlayer:ReturnSP(thiefTroopEntity, callback)
    if self.played then
        self:UpdateSP_()

        self:PlayExploding_()

        local durationMin = 99999
        local duration
        local lightStreakNum = 20
        for i = 1, lightStreakNum do
            local lightStreak = BattleCls.CEffLightStreak.new()
            lightStreak:Init(nil, self.buffEffectsInfo.streak.color, 0.1, 15, 650, 0.05, 0.1, math.random() * (-0.3), 0.5)
        
            local posFrom = self.seal:GetWorldPosSandbox(cc.p(math.random(-20, 20), math.random(-20, 20)))
            posFrom = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posFrom, self.seal:GetWorldHeight()))
        
            local posTo = thiefTroopEntity:GetWorldPosSandbox(cc.p(math.random(-50, 50), math.random(-50, 50)))
            posTo = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(posTo, BattleConfig.Troop.TROOP_HEIGHT))
        
            duration = lightStreak:FlyWithPosPerspective(posFrom, posTo)
            if duration < durationMin then
                durationMin = duration
            end
        end

        DelayCallMgr.DelayCall(function()
            thiefTroopEntity:GetDisplay():PlayEffectsForPartsByConfig(self.buffEffectsInfo.thief, BattleConstants.TROOP_LOC_NONE, nil, callback)
        end, durationMin)

    else
        if nil ~= callback then callback() end
    end
end

function BCSealPlayer:OnDamageResistedForOther(damage, damageType, firstOfMulti)
    if not self.played then return end

    if firstOfMulti then
        self.seal:Hide()
        self:PlayExploding_()
    end
end

function BCSealPlayer:UpdateSP_()
    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    self.ui:FadeIn(0.2)
    self.uiNode.progressSP:SetCurNum(self.buffCmd.sp, false)

    self.hideDelayCall = DelayCallMgr.DelayCall(function()
        self.hideDelayCall = nil
        self.ui:FadeOut(0.5)
    end, 2)
end

function BCSealPlayer:PlayExploding_()
    local effect = BattleHelper.CreateNodeByConfig(self.buffEffectsInfo.explode, false)
    BattleStage.AddNodeToSky(effect, true)
    effect:SetPosSandbox(self.seal:GetWorldPosSandbox())
    effect:SetHeight(self.seal:GetWorldHeight())
    BattleHelper.PlayNodeCreatedByConfig(effect, nil, nil, function()
        BattleStage.RemoveNodeFromSky(effect, true)
    end)
end

return BCSealPlayer