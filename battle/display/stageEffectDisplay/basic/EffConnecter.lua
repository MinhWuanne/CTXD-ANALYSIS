local EffConnecter = class("EffConnecter", BattleCls.CStageEffectDisplay)

local _mathAbs

function EffConnecter:Init(connecter, defaultLayer)
    _mathAbs = math.abs

    BattleCls.CStageEffectDisplay.Init(self, connecter, "connecter")

    self.defaultLayer = defaultLayer

    self.started = false
end

function EffConnecter:Dispose()
    BattleCls.CStageEffectDisplay.Dispose(self)

    self.defaultLayer = nil

    self.started = nil
end

function EffConnecter:Start(fromNode, fromDeltaHeight, toNode, toDeltaHeight, fadeInDuration, callback)
    if not self.started then
        BattleStage.AddStageEffect(self, self.defaultLayer)

        self.node:SetLocalAlpha(0)

        self.started = true
    end

    self.fromNode = fromNode
    self.fromDeltaHeight = fromDeltaHeight
    self.toNode = toNode
    self.toDeltaHeight = toDeltaHeight

    if self.node._fadeAction then
        self.node:RemoveAction(self.node._fadeAction, true)
    end

    self.node._fadeAction = wolf.DoFadeIn:Create(BattleHelper.GetDoActionDuration(fadeInDuration))
    self.node._fadeAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        self.node._fadeAction = nil

        if nil ~= callback then callback() end
    end)
    
    self.node:RunAction(self.node._fadeAction)

    self:Update(0)
end

function EffConnecter:Over(fadeOutDuration, blockStartedEvent, autoDispose, callback)
    if self.started then
        self.started = false

        if self.node._fadeAction then
            self.node:RemoveAction(self.node._fadeAction, not blockStartedEvent)
        end

        self.node._fadeAction = wolf.DoFadeOut:Create(BattleHelper.GetDoActionDuration(fadeOutDuration))
        self.node._fadeAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            self.node._fadeAction = nil

            BattleStage.RemoveStageEffect(self, autoDispose)

            self.fromNode = nil
            self.toNode = nil

            if nil ~= callback then callback() end
        end)
        self.node:RunAction(self.node._fadeAction)

    else
        if autoDispose then
             BattleStage.RemoveStageEffect(self, true)
        end
    end
end

function EffConnecter:Update(delta)
    if false == self.started then return end

    local fromPos
    if iskindof(self.fromNode, "StageEffectDisplay") then
        fromPos = BattleStage.PosPerspectiveToRoot(self.fromNode:GetNode():GetWorldPos(), self.fromDeltaHeight)
    elseif iskindof(self.fromNode, "BattlefieldDisplay") then
        fromPos = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(self.fromNode:GetWorldPosSandbox(), self.fromNode:GetWorldHeight() + self.fromDeltaHeight))
    else
        fromPos = BattleStage.PosPerspectiveToRoot(self.fromNode:GetWorldPos(), self.fromDeltaHeight)
    end

    local toPos
    if iskindof(self.toNode, "StageEffectDisplay") then
        toPos = BattleStage.PosPerspectiveToRoot(self.toNode:GetNode():GetWorldPos(), self.toDeltaHeight)
    elseif iskindof(self.toNode, "BattlefieldDisplay") then
        toPos = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(self.toNode:GetWorldPosSandbox(), self.toNode:GetWorldHeight() + self.toDeltaHeight))
    else
        toPos = BattleStage.PosPerspectiveToRoot(self.toNode:GetParent():GetWorldPos(), self.toDeltaHeight)
    end

    if  (nil == self.fromPos or _mathAbs(fromPos.x - self.fromPos.x) > 2 or _mathAbs(fromPos.y - self.fromPos.y) > 2) or
        (nil == self.toPos or _mathAbs(toPos.x - self.toPos.x) > 2 or _mathAbs(toPos.y - self.toPos.y) > 2)
    then
        self.fromPos = fromPos
        self.toPos = toPos

        self:UpdateConnecterStartEnd_()
    end

    BattleCls.CStageEffectDisplay.Update(self, delta)
end

function EffConnecter:UpdateConnecterStartEnd_()
end

return EffConnecter