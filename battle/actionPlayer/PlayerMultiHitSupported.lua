local PlayerMultiHitSupported = class("PlayerMultiHitSupported", BattleCls.CPlayerBase)

function PlayerMultiHitSupported:DoRun_(srcAct)
    self.multiHitTotal = 1
    self.multiHitDelays = {0}
    self.multiHitCur = 0

    self.controlledByOthers = false

    if nil ~= srcAct and nil ~= srcAct.player then
        local skillInfo = srcAct.player.skillInfo
        if nil ~= skillInfo then
            self.multiHitTotal = skillInfo.multiHitTotal or self.multiHitTotal
            self.multiHitDelays = skillInfo.multiHitDelays or self.multiHitDelays
        
            if nil ~= skillInfo.controlMultiHitByPlayer then
                self.controlledByOthers = skillInfo.controlMultiHitByPlayer 
            end
        end
    end

    self:InitAdditionalParams_(srcAct)

    local function Play(callback)
        local funcChain = FuncChainMgr.GetFuncChain()
        
        local funcs = {}

        for i = 1, self.multiHitTotal do
            local function funcWithDelay(callback)
                DelayCallMgr.DelayCall(function()
                    self:HitOnce(callback)
                end, self.multiHitDelays[i])
            end
            table.insert(funcs, {funcWithDelay})
        end
        
        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    end

    if false == self.controlledByOthers then
        Play()
    end
end

function PlayerMultiHitSupported:InitAdditionalParams_(srcAct)
end

function PlayerMultiHitSupported:SetMultiHit(multiHitTotal)
    assert(true == self.controlledByOthers)
    
    self.multiHitTotal = multiHitTotal
end

function PlayerMultiHitSupported:HitOnce(callback)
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

function PlayerMultiHitSupported:DoHitOnce_(callback)
    if nil ~= callback then callback() end
end

function PlayerMultiHitSupported:FinishPlayer()
    self:RunLeftChildActs_(BattleConstants.PlayActSequence.STEP, nil, function()
        self:RunRealtedActs_(BattleConstants.PlayActSequence.SYNC)
        self:FinishAct_()
    end)
end

return PlayerMultiHitSupported