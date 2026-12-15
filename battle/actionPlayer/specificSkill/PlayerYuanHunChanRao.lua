local PlayerYuanHunChanRao = class("PlayerYuanHunChanRao", BattleCls.CPlayerCommonSkill)

function PlayerYuanHunChanRao:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false
    self.autoRunBuffFriendsBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerYuanHunChanRao:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["transfer_over"] = false
    self.stepConditions["attack_over"] = false
end

function PlayerYuanHunChanRao:OnInfoEvent_(eventName, params, callback)
    if "TRANSFER_TO_TARGET" == eventName then
        local enemySoldiers = self.targetTroopDisplay:GetSoldiers()
        local targetPos = cc.p(
            self.targetTroopEntity:GetPosSandbox().x,
            self.targetTroopDisplay:PosSandboxLocal2World(self.targetTroopDisplay:GetAvatarPosInFormation(enemySoldiers[#enemySoldiers]))).y
        local dir
        if BattleConstants.Side.ATT == self.side then
            targetPos.y = targetPos.y + 100
            dir = 5
        elseif BattleConstants.Side.DEF == self.side then
            targetPos.y = targetPos.y - 100
            dir = 1
        end
        self:TransferHeroTo_(targetPos, dir, function()
            self.stepConditions["transfer_over"] = true
            if nil ~= callback then callback() end
        end)

        if BattleConstants.Side.ATT == self.side then
            BattleStage.FocusCamera(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, 0, BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
        elseif BattleConstants.Side.DEF == self.side then
            BattleStage.FocusCamera(cc.p(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.x, -BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.y), 0,
                BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
        end

    elseif "ATTACK" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:Attack_(function()
                self.stepConditions["attack_over"] = true
                if nil ~= callback then callback() end
            end)
        end, {"transfer_over"})

    elseif "TRANSFER_BACK"  == eventName then
        self:CheckAndRunFuncByConditions_(function()
            local targetPos = self.troopDisplay:GetAvatarPosInFormation(self.hero)
            local dir
            if BattleConstants.Side.ATT == self.side then
                dir = 1
            elseif BattleConstants.Side.DEF == self.side then
                dir = 5
            end
            self:TransferHeroTo_(targetPos, dir, function()
                self:RunBuffFriendsBySkillInfo_()
                if nil ~= callback then callback() end
            end)

            BattleStage.UnFocusCamera(0.1)
        end, {"attack_over"})

    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerYuanHunChanRao:TransferHeroTo_(targetPos, dir, callback)
    self.hero:PlayIdle()

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        local magicPlace1 = BattleHelper.CreateNodeByConfig(self.skillInfo.magicPlace, false)
        magicPlace1:SetPosSandbox(self.hero:GetPosSandbox())
        BattleStage.AddNodeToGround(magicPlace1, true)
        BattleHelper.PlayNodeCreatedByConfig(magicPlace1, nil, nil, function()
            BattleStage.RemoveNodeFromGround(magicPlace1, true)
        end)

        self.hero:FadeOut(0.2, callback)
    end)

    funcChain:PushFunc(function(callback)
        local magicPlace2 = BattleHelper.CreateNodeByConfig(self.skillInfo.magicPlace, false)
        magicPlace2:SetPosSandbox(targetPos)
        BattleStage.AddNodeToGround(magicPlace2, true)
        BattleHelper.PlayNodeCreatedByConfig(magicPlace2, nil, nil, function()
            BattleStage.RemoveNodeFromGround(magicPlace2, true)
        end)

        self.hero:SetPosSandbox(targetPos)
        self.hero:SetDir(dir)

        self.hero:FadeIn(0.2, callback)
    end)

    funcChain:Run(callback)
end

function PlayerYuanHunChanRao:Attack_(callback)
    self.hero:PlaySkill(function()
        self:RunHitEnemiesBySkillInfo_()
    end, callback)
end

return PlayerYuanHunChanRao

