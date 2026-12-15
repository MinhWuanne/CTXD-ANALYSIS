local PlayerQingLongBaiWei = class("PlayerQingLongBaiWei", BattleCls.CPlayerCommonSkill)

function PlayerQingLongBaiWei:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)

    self.rotateAlpha = -120 / 180 * math.pi

    if BattleConstants.Side.ATT == self.side then
        self.rotateCenterPos = cc.p(0, 300)
        self.rotateStartPos = cc.pAdd(cc.p(math.cos(self.rotateAlpha) * self.skillInfo.rotateRadius, math.sin(self.rotateAlpha) * self.skillInfo.rotateRadius), self.rotateCenterPos)

    elseif BattleConstants.Side.DEF == self.side then
        self.rotateCenterPos = cc.p(0, -300)
        self.rotateStartPos = cc.pAdd(cc.p(math.cos(-self.rotateAlpha) * self.skillInfo.rotateRadius, math.sin(-self.rotateAlpha) * self.skillInfo.rotateRadius), self.rotateCenterPos)
    end
end

function PlayerQingLongBaiWei:Update(delta)
    if nil ~= self.rotateElapsed then
        self.rotateElapsed = self.rotateElapsed + delta

        local rotateTheta
        if BattleConstants.Side.ATT == self.side then
            rotateTheta = (self.rotateElapsed / self.skillInfo.rotateDuration) * math.pi * 2 + self.rotateAlpha
        elseif BattleConstants.Side.DEF == self.side then
            rotateTheta = - (self.rotateElapsed / self.skillInfo.rotateDuration) * math.pi * 2 - self.rotateAlpha
        end

        local pos = cc.pAdd(cc.p(math.cos(rotateTheta) * self.skillInfo.rotateRadius, math.sin(rotateTheta) * self.skillInfo.rotateRadius), self.rotateCenterPos)
        self.hero:SetPosSandbox(pos)
    end

    BattleCls.CPlayerCommonSkill.Update(self, delta)
end

function PlayerQingLongBaiWei:OnSkillReleasing_(event)
    local eventName = event:GetData_object():GetEventName()

    if "MOVE" == eventName then
        self:Move_()
    elseif "ROTATE" == eventName then
        self:Rotate_()
    elseif "FINISH_ROTATE" == eventName then
        self:FinishRotate_()
    else
        BattleCls.CPlayerCommonSkill.OnSkillReleasing_(self, event)
    end
end

function PlayerQingLongBaiWei:Move_()
    self.hero:MoveInSandbox(self.rotateStartPos, 0.3)
end

function PlayerQingLongBaiWei:Rotate_()
    self.hero:StopMoveInSandbox()
    self.hero:SetPosSandbox(self.rotateStartPos)

    self.rotateEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.rotate, true)
    self.hero:AddBoundEffectToUpper(self.rotateEffect, true)

    BattleStage.RemoveNodeFromUnitLayer(self.hero, false)
    BattleStage.AddNodeToSky(self.hero, true)

    self.rotateElapsed = 0

    self:RunHitEnemiesBySkillInfo_()
end

function PlayerQingLongBaiWei:FinishRotate_()
    BattleStage.RemoveNodeFromSky(self.hero, false)
    BattleStage.AddNodeToUnitLayer(self.hero, true)
    self.hero:SetPosSandbox(self.rotateStartPos)

    self.rotateEffect:FadeOut(0.2, function()
        self.hero:RemoveBoundEffectFromUpper(self.rotateEffect, true)
        self.rotateEffect = nil
    end)

    self.rotateElapsed = nil
end

return PlayerQingLongBaiWei