local PlayerAoXiaoSiFang = class("PlayerAoXiaoSiFang", BattleCls.CPlayerCommonSkill)

function PlayerAoXiaoSiFang:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["hide_over"] = false
    self.stepConditions["transfer_1_over"] = false
    self.stepConditions["transfer_2_over"] = false
end

function PlayerAoXiaoSiFang:Prepare_(callback)
    if BattleConstants.Side.ATT == self.side then
        BattleStage.FocusCamera(cc.p(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.x, -BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.y), 0,
            BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
    elseif BattleConstants.Side.DEF == self.side then
        BattleStage.FocusCamera(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, 0, BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
    end

    BattleCls.CPlayerCommonSkill.Prepare_(self, callback)
end

function PlayerAoXiaoSiFang:OnInfoEvent_(eventName, params, callback)
    if "HIDE" == eventName then
        self.hero:FadeOut(0.2, function()
            self.stepConditions["hide_over"] = true
            if nil ~= callback then callback() end
        end)

    elseif "TRANSFER_1" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            local targetPos = BattleConfig.GetTroopPos(BattleHelper.CalcEnemyTargetLoc(self.act.targetSelectType, self.enemyLocs))
            if BattleConstants.Side.ATT == self.side then
                targetPos.y = targetPos.y + 200
            elseif BattleConstants.Side.DEF == self.side then
                targetPos.y = targetPos.y - 200
            end

            self:TransferHeroTo_(targetPos, true, function()
                self.stepConditions["transfer_1_over"] = true
                if nil ~= callback then callback() end
            end)

            if BattleConstants.Side.ATT == self.side then
                BattleStage.FocusCamera(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, 0, BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
            elseif BattleConstants.Side.DEF == self.side then
                BattleStage.FocusCamera(cc.p(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.x, -BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.y), 0,
                    BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
            end
        end, {"hide_over"})

    elseif "TRANSFER_2" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            local targetPos = BattleConfig.GetTroopPos(BattleHelper.CalcEnemyTargetLoc(self.act.targetSelectType, self.enemyLocs))
            if BattleConstants.Side.ATT == self.side then
                targetPos.y = targetPos.y - 200
            elseif BattleConstants.Side.DEF == self.side then
                targetPos.y = targetPos.y + 200
            end

            self:TransferHeroTo_(targetPos, true, function()
                self.stepConditions["transfer_2_over"] = true
                if nil ~= callback then callback() end
            end)
        end, {"transfer_1_over"})
    
    elseif "SHOW" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            local targetPos = self.troopDisplay:GetAvatarPosInFormation(self.hero)
            if BattleConstants.Side.ATT == self.side then
            elseif BattleConstants.Side.DEF == self.side then
            end
            self:TransferHeroTo_(targetPos, false, callback)

            BattleStage.UnFocusCamera(0.1)
        end, {"transfer_2_over"})
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerAoXiaoSiFang:TransferHeroTo_(targetPos, flash, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        local effect = BattleHelper.CreateNodeByConfig(self.skillInfo.transfer, false)
        effect:SetPosSandbox(targetPos)
        BattleStage.AddNodeToSky(effect, true)
        BattleHelper.PlayNodeCreatedByConfig(effect, nil, nil, function()
            BattleStage.RemoveNodeFromSky(effect, true)
        end)

        self.hero:SetPosSandbox(targetPos)
        self.hero:FadeIn(0.05, callback)
    end)
    funcChain:PushDelay(0.3)
    if flash then
        funcChain:PushFunc(function(callback)
            self.hero:FadeOut(0.05, callback)
        end)
    end

    funcChain:Run(callback)
end

return PlayerAoXiaoSiFang