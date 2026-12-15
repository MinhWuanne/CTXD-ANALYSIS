local EffParaCurve = class("EffParaCurve", BattleCls.CStageEffectDisplay)

function EffParaCurve:Init(node, speed, rotate, modifyTargetPosByHalfNodeWidth, paraRate, ease, easeParams)
    self.speed = speed or 1500
    self.rotate = rotate or false
    self.modifyTargetPosByHalfNodeWidth = modifyTargetPosByHalfNodeWidth or false
    self.ease = ease
    self.easeParams = easeParams

    BattleCls.CStageEffectDisplay.Init(self, node, "para curve")
    BattleStage.AddStageEffect(self, 2)

    self.node:Hide()

    self.paraRate = paraRate or 0.3
end

function EffParaCurve:Fly(fromWorldPosSandbox, fromHeight, targetWorldPosSandbox, targetHeight, callback)
    self.fromWorldPosSandbox = fromWorldPosSandbox
    self.fromHeight = fromHeight
    self.targetWorldPosSandbox = targetWorldPosSandbox
    self.targetHeight = targetHeight

    local from = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(fromWorldPosSandbox, fromHeight))
    local to = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(targetWorldPosSandbox, targetHeight))

    return self:FlyWithPosPerspective(from, to, callback)
end

function EffParaCurve:FlyWithPosPerspective(fromScreen, toScreen, callback)
    local from = self.node:GetParent():PosWorld2Local(fromScreen)
    local to = self.node:GetParent():PosWorld2Local(toScreen)


    if true == self.modifyTargetPosByHalfNodeWidth then
        local arrowLength = self.node:GetRect().w
        to = cc.pAdd(cc.pMul(cc.pNormalize(cc.pSub(to, from)), cc.pGetDistance(from, to) - arrowLength / 2), from)
    end

    local distance = cc.pGetLength(cc.pSub(to, from))
    local duration = distance / self.speed
    local mid = cc.pMidpoint(from, to)
    mid.y = mid.y + distance * self.paraRate

    local function OnFlyOver()
        self.node:Stop()

        self:OnFlyOver_()

        if nil ~= callback then
            callback()
        end
    end

    self.node:SetLocalPos(from)
    self.node:SetLocalAlpha(0)

    self:OnFlyStart_()

    local fadeIn = wolf.DoFadeIn:Create(BattleHelper.GetDoActionDuration(duration) * 0.1)

    local bezier = wolf.DoBezierTo:Create(BattleHelper.GetDoActionDuration(duration), to, mid, mid)

    local spawn

    if true == self.rotate then
        local startVec = cc.pSub(mid, from)
        local startTheta = Utils.CalRotByVec(startVec.x, startVec.y)
        local endVec = cc.pSub(to, mid)
        local endTheta = Utils.CalRotByVec(endVec.x, endVec.y)
    
        self.node:SetLocalRotate(-startTheta)
        local rotate = wolf.DoRotateTo:Create(BattleHelper.GetDoActionDuration(duration), -endTheta)

        spawn = wolf.DoSpawn:Create(fadeIn, bezier, rotate)
    else
        spawn = wolf.DoSpawn:Create(fadeIn, bezier)
    end
       
    local fadeOut = wolf.DoFadeOut:Create(BattleHelper.GetDoActionDuration(0.1))
    local sequence = wolf.DoSequence:Create(spawn, fadeOut)

    if self.ease then
        sequence = BattleHelper.CreateEase(sequence, self.ease, self.easeParams)
    end

    sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, OnFlyOver)
    self.node:RunAction(sequence)

    return duration
end

function EffParaCurve:OnFlyStart_()
    self.node:Show()
end

function EffParaCurve:OnFlyOver_()
    BattleStage.RemoveStageEffect(self, true)
end

return EffParaCurve