local TextNode = class("TextNode")

function TextNode:Init(uiTemplate)
    self.node = wolf.UnitUIMgr:CreateUITemplate(uiTemplate)
    assert(nil ~= self.node)
    self.node:NotReleaseByParent()
end

function TextNode:Dispose()
    self.node:LeaveParent()
    self.node:UnActive()
    self.node = nil
end

function TextNode:GetNode()
    return self.node
end

function TextNode:Show(pos, layerLevel, owner, callback)
    if nil == layerLevel then layerLevel = 1 end

    BattleStage.AddText(self, layerLevel)
    local localPos = self.node:GetParent():PosWorld2Local(pos)
    self.node:SetLocalPos(localPos)

    self.callback = function()
        if nil ~= owner and BattleTextNodePool.nodeShowing[layerLevel][owner] == self then
            BattleTextNodePool.nodeShowing[layerLevel][owner] = nil
        end
        if nil ~= callback then callback() end
    end

    self:Animate_()

    if nil ~= owner then
        if nil ~= BattleTextNodePool.nodeShowing[layerLevel][owner] then
            BattleTextNodePool.nodeShowing[layerLevel][owner]:PushUpBy(self)
        end
        BattleTextNodePool.nodeShowing[layerLevel][owner] = self
    end
end


function TextNode:PushUpBy(textNode)
    local distance = self.node:GetLocalPos().y - textNode.node:GetLocalPos().y - (textNode.node:GetSize().y / 2 + self.node:GetSize().y / 2)

    local INTERVAL = 35
    if distance < INTERVAL then
        self.node:RemoveAllAction()

        local moveBy = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.25), cc.p(0, INTERVAL - distance))
        local fadeOut = wolf.DoFadeOut:Create(self.node:GetLocalAlpha() / 255 * BattleHelper.GetDoActionDuration(1.1))
        local sequence = wolf.DoSequence:Create(moveBy, fadeOut)

        sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, function() self:OnAnimationFinished_() end)
        self.node:RunAction(sequence)
    end
end

function TextNode:Stop(autoRemove)
    self:StopAnimate_()

    if autoRemove then
        BattleStage.RemoveText(self)
    end

    self:Reset_()

    BattleTextNodePool.RecycleTextNode(self)
end

function TextNode:Animate_()
    local doAlpha = wolf.DoAlpha:Create(255)
    self.node:RunAction(doAlpha)
    local move1 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.15), cc.p(0, 30))
    local moveEase1 = wolf.DoEaseOut:Create(move1, 3)

    local delay = wolf.DoDelayTime:Create(BattleHelper.GetDoActionDuration(0.8))

    local move2 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.4), cc.p(0, 60))
    local moveEase2 = wolf.DoEaseIn:Create(move2, 3)
    local fadeOut = wolf.DoFadeOut:Create(BattleHelper.GetDoActionDuration(0.4))
    local spawn2 = wolf.DoSpawn:Create(moveEase2, fadeOut)

    local sequence = wolf.DoSequence:Create(moveEase1, delay, spawn2)
    sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, function() self:OnAnimationFinished_() end)
    self.node:RunAction(sequence)
end

function TextNode:StopAnimate_()
    self.node:RemoveAllAction()
end

function TextNode:OnAnimationFinished_()
    self.callback()
    self.callback = nil

    BattleStage.RemoveText(self)

    self:Reset_()

    BattleTextNodePool.RecycleTextNode(self)
end

function TextNode:Reset_()
    self.node:RemoveAllAction()
    self.node:SetLocalAlpha(255)
    self.node:SetLocalScale(cc.p(1, 1))
    self.node:SetLocalRotate(0)
end

return TextNode