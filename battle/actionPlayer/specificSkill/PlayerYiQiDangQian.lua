local PlayerYiQiDangQian = class("PlayerYiQiDangQian", BattleCls.CPlayerCommonSkill)

function PlayerYiQiDangQian:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerYiQiDangQian:Update(delta)
    BattleCls.CPlayerCommonSkill.Update(self, delta)

    if true == self.moving then
        local side = self:CalcSide_()
        if side ~= self.preSide then
            self.combo = self.combo + 1
            if self.combo > 1 then
                local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.COMBO)
                textNode:Show(self.targetTroopDisplay:GetShowTextPos(), self.combo, 1, nil, nil)
            end
            self:RunNextHitActGroup_()
            self.preSide = side
        end
    end
end

function PlayerYiQiDangQian:Skill_(callback)
    self.startPos = self.hero:GetPosSandbox()
    self.preSide = self:CalcSide_()
    self.combo = 0

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {BattleCls.CPlayerYiQiDangQian.RunHitsWithMoving_, self},
        {BattleCls.CPlayerCommonSkill.Skill_, self}
    )

    funcChain:Run(callback)
end

function PlayerYiQiDangQian:RunHitsWithMoving_(callback)
    self.moving = true

    local mySide = self.side
    local targetSide = 1 - mySide
    local targetTroopPos = BattleConfig.GetTroopPos(self.act.targetTroop)

    local function RunHitWithMovingOnce(dir, callback)
        local moveTarget = nil

        if dir == mySide then
            moveTarget = cc.p(targetTroopPos.x, targetTroopPos.y)
            if BattleConstants.Side.ATT == dir then 
                moveTarget.y = 1100
            elseif BattleConstants.Side.DEF == dir then
                moveTarget.y = -1100
            end

        else
            moveTarget = self.startPos
        end

        if BattleConstants.Side.ATT == dir then
            self.hero:SetDir(1)
        elseif BattleConstants.Side.DEF == dir then
            self.hero:SetDir(5)
        end
        self.hero:PlaySkill()
        self.hero:PlayEffectsByConfig(self.skillInfo.release.effectsOnMe.hero, dir, self.act.targetTroop)

        self.skillInfo.attackerPosAbsolute = self.hero:GetPosSandbox()

        self.hero:PlayMove_(moveTarget, 0.6, "DoEaseIn", {4}, false, false, function()
            self:Update(0)
            if nil ~= callback then callback() end
        end)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    local dir = self.side

    for _, actGroup in pairs(self.actGroupsOfHit) do
        assert(actGroup.actBatches[1].srcTroop == self.act.targetTroop)
        
        funcChain:PushFunc(RunHitWithMovingOnce, dir)
        dir = 1 - dir
    end

    funcChain:Run(function()
        self.hero:PlayIdle()
        self.moving = false

        if nil ~= callback then callback() end
    end)
end

function PlayerYiQiDangQian:CalcSide_()
    if self.hero:GetPosSandbox().y > self.targetTroopEntity:GetPosSandbox().y then
        return 0
    end
    return 1
end

return PlayerYiQiDangQian