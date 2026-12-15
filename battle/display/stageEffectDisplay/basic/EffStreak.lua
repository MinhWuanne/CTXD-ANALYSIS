local EffStreak = class("EffStreak", BattleCls.CStageEffectDisplay)

function EffStreak:Init(motionStreak, headNode, fadeDuration)
    BattleCls.CStageEffectDisplay.Init(self, motionStreak, "streak")

    self.headNode = headNode
    self.fadeDuration = fadeDuration

    self.started = false
end

function EffStreak:Disopse()
    self.wolfNodeHead = nil
    
    self.headNode = nil
    self.fadeDuration = nil

    self.started = nil

    BattleCls.CStageEffectDisplay.Dispose(self)
end

function EffStreak:Start()
    BattleStage.AddStageEffect(self, 2)
    
    self.started = true
    self:Update(0)
end

function EffStreak:Over(autoDispose)
    self:Update(0)
    self.started = false
    DelayCallMgr.DelayCall(function()
        BattleStage.RemoveStageEffect(self, autoDispose)
    end, self.fadeDuration)
end

function EffStreak:Update(delta)
    if false == self.started then return end

    local pos
    if iskindof(self.headNode, "StageEffectDisplay") then
        pos = self.headNode:GetNode():GetWorldPos()
    elseif iskindof(self.headNode, "BattlefieldDisplay") then
        pos = BattleStage.CalcPosPerspective(self.headNode:GetWorldPosSandbox(), self.headNode:GetWorldHeight())
    else
        pos = self.headNode:GetWorldPos()
    end

    -- set pos of motionStreak
    if nil == self.pos or math.abs(pos.x - self.pos.x) > 2 or math.abs(pos.y - self.pos.y) > 2 then
        self.node:SetLocalPos(self.node:GetParent():PosWorld2Local(pos))
        self.pos = pos
    end

    BattleCls.CStageEffectDisplay.Update(self, delta)
end

return EffStreak
