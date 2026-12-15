local PlayerDamageTransferBridge = class("PlayerDamageTransferBridge", BattleCls.CPlayerBase)

function PlayerDamageTransferBridge:Run(act, srcAct)
    assert(iskindof(act.parentAct, "ActHurt"))

    BattleCls.CPlayerBase.Run(self, act, srcAct)
end

function PlayerDamageTransferBridge:DoRun_(srcAct)
    self.multiHitTotal = self.multiHitTotal or 1
    self.multiHitCritAt = self.multiHitCritAt or 1
    
    self.multiHitCur = 0

    self:SetSkillInfo_()

    self.hitActs = self.act:SearchActChildren(function(act)
        return  (BattleConstants.ActType.HURT == act.type or
                BattleConstants.ActType.MISS == act.type or
                BattleConstants.ActType.DODGE == act.type or
                BattleConstants.ActType.EVADE == act.type) and
                not act.started
    end)
    self.hitPlayers = {}

    self:PlayChildActs_(self.hitActs)
end

function PlayerDamageTransferBridge:SetSkillInfo_()
    self.skillInfo = {}
    self.skillInfo.controlMultiHitByPlayer = true
end

function PlayerDamageTransferBridge:OnActRun_(act, player)
    BattleCls.CPlayerBase.OnActRun_(self, act, player)

    if false ~= table.indexof(self.hitActs, act) then
        player:SetMultiHit(self.act.parentAct.player.multiHitTotal, self.act.parentAct.player.multiHitCritAt)
        table.insert(self.hitPlayers, player)
    end
end

function PlayerDamageTransferBridge:SetMultiHit(multiHitTotal, multiHitCritAt)
    self.multiHitTotal = multiHitTotal
    self.multiHitCritAt = multiHitCritAt

    for _, player in pairs(self.hitPlayers) do
        player:SetMultiHit(self.multiHitTotal, self.multiHitCritAt)
    end
end

function PlayerDamageTransferBridge:HitOnce(callback)
    assert(self.multiHitCur + 1 <= self.multiHitTotal)

    self.multiHitCur = self.multiHitCur + 1

    local multiHitCur = self.multiHitCur
    local function OnHitFinished()
        if nil ~= callback then callback() end

        if multiHitCur == self.multiHitTotal then
            self:FinishPlayer()
        end
    end

    BattleStage.AddTroopUpModal(self.act.srcTroop)

    self:DoHitOnce_(OnHitFinished)
end

function PlayerDamageTransferBridge:DoHitOnce_(callback)
    local funcs = {}
    local funcChain = FuncChainMgr:GetFuncChain()
    
    for _, hitPlayer in pairs(self.hitPlayers) do
        table.insert(funcs, {function(callback)
            hitPlayer:HitOnce(callback)
        end})
    end
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerDamageTransferBridge:FinishPlayer()
    self:RunLeftChildActs_(BattleConstants.PlayActSequence.STEP, nil, function()
        self:RunRealtedActs_(BattleConstants.PlayActSequence.SYNC)
        self:FinishAct_()
    end)
end

return PlayerDamageTransferBridge
