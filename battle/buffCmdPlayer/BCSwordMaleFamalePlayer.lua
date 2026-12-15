local BCSwordMaleFamalePlayer = class("BCSwordMaleFamalePlayer", BattleCls.CBCStatusPlayer)

function BCSwordMaleFamalePlayer:Init(troopEntity, buffCmd)
    BattleCls.CBCStatusPlayer.Init(self, troopEntity, buffCmd)

    self.swordNode = nil

    if BattleConstants.BuffCmdStatusType.SWORD_FEMALE == self.buffCmd.status then
        self.mate = BattleConstants.BuffCmdStatusType.SWORD_MALE
    elseif BattleConstants.BuffCmdStatusType.SWORD_MALE == self.buffCmd.status then
        self.mate = BattleConstants.BuffCmdStatusType.SWORD_FEMALE
    end

    self.movedToSide = false

    self.reShowSwordAfterAttackingDelayCall = nil
end

function BCSwordMaleFamalePlayer:Dispose()
    self.swordNode = nil
    self.mate = nil
    self.movedToSide = nil

    if nil ~= self.reShowSwordAfterAttackingDelayCall then
        DelayCallMgr.CancelDelayCall(self.reShowSwordAfterAttackingDelayCall)
        self.reShowSwordAfterAttackingDelayCall = nil
    end

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCSwordMaleFamalePlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCStatusPlayer.Play_(self, showText)

    if not self.troopEntity:GetData().isSoldierTroop then
        self.swordNode = self.effectsOnHero[BattleConstants.EffectLayer.UPPER][1]
    else
        self.swordNode = self.effectsOnTroop[BattleConstants.EffectLayer.UPPER][1]
    end
    assert(nil ~= self.swordNode and "number" ~= type(self.swordNode))
end

function BCSwordMaleFamalePlayer:FadeOut_(duration, callback)
    if nil ~= self.reShowSwordAfterAttackingDelayCall then
        DelayCallMgr.CancelDelayCall(self.reShowSwordAfterAttackingDelayCall)
        self.reShowSwordAfterAttackingDelayCall = nil
    end

    BattleCls.CBCStatusPlayer.FadeOut_(self, duration, callback)
end

function BCSwordMaleFamalePlayer:Update(delta)
    if not self.played then return end

    local matePlayer = self.troopEntity.buffStatusPlayers[self.mate]
    if nil ~= matePlayer and matePlayer.played then
        if not matePlayer.movedToSide then
            matePlayer:MoveToSide_()
        end
    else
        if self.movedToSide then
            self:MoveToCenter_()
        end
    end
end

function BCSwordMaleFamalePlayer:MoveToSide_()
    if BattleConstants.BuffCmdStatusType.SWORD_FEMALE == self.buffCmd.status then
        self.swordNode:MoveInSandbox(cc.p(20, 0), 0.3)
    elseif BattleConstants.BuffCmdStatusType.SWORD_MALE == self.buffCmd.status then
        self.swordNode:MoveInSandbox(cc.p(-20, 0), 0.3)
    end

    self.movedToSide = true
end

function BCSwordMaleFamalePlayer:MoveToCenter_()
    self.swordNode:MoveInSandbox(cc.p(0, 0), 0.3)

    self.movedToSide = false
end

function BCSwordMaleFamalePlayer:Attack(targetTroop, callback)
    if self.played then
        local swordCopy = BattleHelper.CreateNodeByConfig(self.swordNode.info, false, self.troopEntity:GetData(), targetTroop:GetLoc())
        swordCopy:SetPosSandbox(self.swordNode:GetWorldPosSandbox())
        swordCopy:SetScaleSandbox(self.swordNode:GetWorldScaleSandbox())
        swordCopy:SetHeight(self.swordNode:GetWorldHeight())
        swordCopy:GetNodeBattlefield():SetLocalRotate(self.swordNode:GetNodeBattlefield():GetLocalRotate())
        
        BattleStage.AddNodeToSky(swordCopy, true)

        local function Rotate(callback)
            local from = BattleStage.CalcPosPerspective(swordCopy:GetPosSandbox(), swordCopy:GetHeight())
            local to = BattleStage.CalcPosPerspective(targetTroop:GetPosSandbox(), BattleConfig.Troop.TROOP_HEIGHT)
            local targetRotate = - math.atan2(to.y - from.y, to.x - from.x) / math.pi * 180
            local rotate = wolf.DoRotateTo:Create(0.3, targetRotate)
            if nil ~= callback then
                rotate:AddEventLua(Evt.Evt_Core_DoAction_Over, callback)
            end
            swordCopy:GetNodeBattlefield():RunAction(rotate)
        end

        local function Shoot(callback)
            swordCopy:MoveInSandbox(targetTroop:GetPosSandbox(), 0.2, nil, nil, callback)
        end

        local funcChain = FuncChainMgr.GetFuncChain()        
        funcChain:PushFunc(Rotate)
        funcChain:PushFunc(Shoot)
        funcChain:Run(function()
            BattleStage.RemoveNodeFromSky(swordCopy, true)
            if nil ~= callback then callback() end
        end)

        self.swordNode:FadeOut(0)

        self.reShowSwordAfterAttackingDelayCall = DelayCallMgr.DelayCall(function()
            self.reShowSwordAfterAttackingDelayCall = nil

            self.swordNode:FadeIn(0.5)
        end, 1)
    
    else
        if nil ~= callback then callback() end
    end
end

function BCSwordMaleFamalePlayer:OnDamageResistedForOther(damage, damageType, firstOfMulti)
    if not self.played then return end

    if firstOfMulti then
        self.swordNode:FadeOut(0.2)

        if nil ~= self.reShowSwordAfterAttackingDelayCall then
            DelayCallMgr.CancelDelayCall(self.reShowSwordAfterAttackingDelayCall)
            self.reShowSwordAfterAttackingDelayCall = nil
        end
    end
end

return BCSwordMaleFamalePlayer