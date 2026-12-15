local EffLightStreak = class("EffLightStreak", BattleCls.CStageEffectDisplay)

function EffLightStreak:Init(headNode, color, streakFadeDuration, streakStroke, speed, curvatureMin, curvatureMax, ctrl1Pos, ctrl2Pos, minDuration)
    self.color = color
    self.streakFadeDuration = streakFadeDuration
    self.streakStroke = streakStroke
   
    BattleCls.CStageEffectDisplay.Init(self, headNode or display.newNode())

    self.speed = speed or 1500
    self.curvatureMin = curvatureMin or 0
    self.curvatureMax = curvatureMax or 0
    self.ctrl1Pos = ctrl1Pos or 0.2
    self.ctrl2Pos = ctrl2Pos or 0.5
    self.minDuration = minDuration or 0.4 -- for streak effect

    self.autoDispose = true
end

function EffLightStreak:Fly(fromWorldPosSandbox, fromHeight, targetWorldPosSandbox, targetHeight, callback)
    self.fromWorldPosSandbox = fromWorldPosSandbox
    self.fromHeight = fromHeight
    self.targetWorldPosSandbox = targetWorldPosSandbox
    self.targetHeight = targetHeight

    local from = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(fromWorldPosSandbox, fromHeight))
    local to = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(targetWorldPosSandbox, targetHeight))

    return self:FlyWithPosPerspective(from, to, callback) 
end

function EffLightStreak:FlyWithPosPerspective(fromSreen, toScreen, callback)
    BattleStage.AddStageEffect(self, 2)

    local motionStreak = wolf.DisplayMotionStreak:Create(self.streakFadeDuration, 0.1, self.streakStroke, self.color, "Data/Art/Frame/battle/other/streak.png")
    local streak = BattleCls.CEffStreak.new()
    streak:Init(motionStreak, self, self.streakFadeDuration)

    local from = self.node:GetParent():PosWorld2Local(fromSreen)
    local to = self.node:GetParent():PosWorld2Local(toScreen)

    self.node:SetLocalPos(from)
    streak.node:SetLocalPos(from)

    local displacement = cc.pSub(to, from)
    local dir = cc.pNormalize(displacement)
    local distance = cc.pGetLength(displacement)
    local duration = distance / self.speed
    if duration < self.minDuration then
        duration = self.minDuration
    end

    local ctrl1 = cc.pAdd(from, cc.pMul(dir, distance * self.ctrl1Pos))
    local ctrl2 = cc.pAdd(from, cc.pMul(dir, distance * self.ctrl2Pos))
    local sign = -1
    if math.random() > 0.5 then sign = 1 end
    local delta = distance * (math.random() * (self.curvatureMax - self.curvatureMin) + self.curvatureMin) * sign

    local verticalDir = cc.p(-dir.y, dir.x)
    ctrl1 = cc.pAdd(ctrl1, cc.pMul(verticalDir, delta))
    ctrl2 = cc.pAdd(ctrl1, cc.pMul(verticalDir, delta * 0.5))

    local function OnFlyOver()
        streak:Over(true)
        BattleStage.RemoveStageEffect(self, true)

        if nil ~= callback then
            callback()
        end
    end

    local bezier = wolf.DoBezierTo:Create(BattleHelper.GetDoActionDuration(duration), to, ctrl1, ctrl2)

    local ease = wolf.DoEaseIn:Create(bezier, 3)
    ease:AddEventLua(Evt.Evt_Core_DoAction_Over, OnFlyOver)
    self.node:RunAction(ease)

    streak:Start()

    return duration
end

return EffLightStreak