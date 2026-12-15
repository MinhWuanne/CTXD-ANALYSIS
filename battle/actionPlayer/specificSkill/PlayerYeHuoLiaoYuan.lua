local PlayerYeHuoLiaoYuan = class("PlayerYeHuoLiaoYuan", BattleCls.CPlayerCommonSkill)

function PlayerYeHuoLiaoYuan:Update(delta)
    BattleCls.CPlayerCommonSkill.Update(self, delta)

    if nil ~= self.streak then
        self.streak:Update(delta)
    end
end

function PlayerYeHuoLiaoYuan:OnSkillReleasing_(event)
    local eventName = event:GetData_object():GetEventName()

    if "ATT1" == eventName then
        self:Attack1_()
    elseif "ATT2" == eventName then
        self:Attack2_()
    else
        BattleCls.CPlayerCommonSkill.OnSkillReleasing_(event, self)
    end
end

function PlayerYeHuoLiaoYuan:Attack1_()
    local wheel = BattleHelper.CreateNodeByConfig(self.skillInfo.wheel1, true, self.side, BattleConstants.TROOP_LOC_NONE)

    local from = self.hero:GetPosSandbox()
    local to = self.targetHero:GetWorldPosSandbox()

    wheel:SetPosSandbox(from)
    wheel:SetHeight(60)
    wheel:SetScaleSandbox(0.3)

    BattleStage.AddNodeToSky(wheel, true)

    local displacement = cc.pSub(to, from)
    local dir = cc.pNormalize(displacement)
    local verticalDir = cc.p(-dir.y, dir.x)
    local distance = cc.pGetLength(displacement)
    local ctrl1 = cc.pAdd(from, cc.pMul(dir, distance * 0.7))
    local ctrl2 = cc.pAdd(from, cc.pMul(dir, distance * 0.7))
    local delta = distance * 0.3
    ctrl1 = cc.pAdd(ctrl1, cc.pMul(verticalDir, -delta))
    ctrl2 = cc.pAdd(ctrl2, cc.pMul(verticalDir, delta))

    local duration = 0.5

    local bezierGo = wolf.DoBezierTo:Create(BattleHelper.GetDoActionDuration(duration * 0.5), to, ctrl1, ctrl1)
    local bezierBack = wolf.DoBezierTo:Create(BattleHelper.GetDoActionDuration(duration * 0.5), from, ctrl2, ctrl2)

    bezierGo:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        self:RunSpecificHitForHitPlayersOfRunning_("hittedWheel1")
    end)

    local bezierSequence = wolf.DoSequence:Create(bezierGo, bezierBack)

    local zoomIn = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(duration * 0.65), 1)
    local zoomOut = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(duration * 0.35), 0.3)
    local zoomSequence = wolf.DoSequence:Create(zoomIn, zoomOut)
    local spawn = wolf.DoSpawn:Create(bezierSequence, zoomSequence)

    wheel:RunAction(spawn, {BattleConstants.WolfActionType.POS, BattleConstants.WolfActionType.SCALE}, function()
        DelayCallMgr.DelayCall(function()
            BattleStage.RemoveNodeFromSky(wheel, true)
        end, DelayCallMgr.NEXT_FRAME)
    end)
end

function PlayerYeHuoLiaoYuan:Attack2_()
    local wheel = BattleHelper.CreateNodeByConfig(self.skillInfo.wheel2, true, self.side, BattleConstants.TROOP_LOC_NONE)

    local from = self.hero:GetPosSandbox()
    if BattleConstants.Side.ATT == self.side then
        from = cc.pAdd(from, cc.p(0, 50))
    elseif BattleConstants.Side.DEF == self.side then
        from = cc.pAdd(from, cc.p(0, 50))
    end
    local to1 = self.targetHero:GetWorldPosSandbox()
    local distance = cc.pGetDistance(from, to1)
    local duration = 0.3
    local speed = distance / duration

    wheel:SetPosSandbox(from)
    wheel:SetHeight(60)
    wheel:SetScaleSandbox(0.3)

    local scale = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.1), 1)
    wheel:RunAction(scale, {BattleConstants.WolfActionType.SCALE})

    BattleStage.AddNodeToSky(wheel, true)

    self.streak = BattleCls.CDispStreak.new()
    self.streak:Init(self.skillInfo.streak, wheel, self.side, false)
    self.streak:Start()

    wheel:MoveInSandbox(to1, duration, nil, nil, function()
        self:RunSpecificHitForHitPlayersOfRunning_("hittedWheel2")
        
        local to2
        if BattleConstants.Side.ATT == self.side then
            to2 = cc.p(to1.x, 1000)
        elseif BattleConstants.Side.DEF == self.side then
            to2 = cc.p(to1.x, -1000)
        end

        distance = cc.pGetDistance(to1, to2)
        duration = distance / speed
        wheel:MoveInSandbox(to2, duration, nil, nil, function()
            BattleStage.RemoveNodeFromSky(wheel, true)

            self.streak:Over()
            self.streak:Dispose()
            self.streak = nil
        end)
    end)
end

return PlayerYeHuoLiaoYuan
