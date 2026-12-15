local PlayerFeiHongHengJiang = class("PlayerFeiHongHengJiang", BattleCls.CPlayerCommonSkill)

function PlayerFeiHongHengJiang:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)

    self:ClassifyHits_()
end

function PlayerFeiHongHengJiang:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["hide_over"] = false
    self.stepConditions["first_att_over"] = false
end

function PlayerFeiHongHengJiang:ClassifyHits_()
    self.actGroupsByLoc = {}

    local hitAct
    for _, actGroup in pairs(self.actGroupsOfHit) do
        hitAct = actGroup.actBatches[1]
        if nil == self.actGroupsByLoc[hitAct.srcTroop] then
            self.actGroupsByLoc[hitAct.srcTroop] = {}
        end

        table.insert(self.actGroupsByLoc[hitAct.srcTroop], actGroup)
    end
end

function PlayerFeiHongHengJiang:OnInfoEvent_(eventName, params, callback)
    if "HIDE" == eventName then
        self.hero:FadeOut(0.2, function()
            self.stepConditions["hide_over"] = true
            if nil ~= callback then callback() end
        end)
    
    elseif "FIRST_ATT" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            local targetPos = BattleConfig.GetTroopPos(BattleHelper.CalcEnemyTargetLoc(self.act.targetSelectType, self.enemyLocs))
            if BattleConstants.Side.ATT == self.side then
                targetPos.y = targetPos.y - 200
            elseif BattleConstants.Side.DEF == self.side then
                targetPos.y = targetPos.y + 200
            end

            self:TransferHeroTo_(targetPos, function()
                self:DoFirstAttack_()
                self.hero:FadeOut(0.2, function()
                    self.stepConditions["first_att_over"] = true
                    if nil ~= callback then callback() end
                end)
            end)
        end, {"hide_over"})
    
    elseif "ADDITIONAL_ATT_AND_SHOW" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            local funcChain = FuncChainMgr.GetFuncChain()

            local targetPos
            local combo = 1
            for loc, actGroups in pairs(self.actGroupsByLoc) do
                if 2 == #actGroups then
                    funcChain:PushFunc(function(callback)
                        targetPos = BattleConfig.GetTroopPos(loc)
                        if BattleConstants.Side.ATT == self.side then
                            targetPos.y = targetPos.y - 200
                        elseif BattleConstants.Side.DEF == self.side then
                            targetPos.y = targetPos.y + 200
                        end

                         self:TransferHeroTo_(targetPos, function()
                            combo = combo + 1
                            self:DoAdditionalAttack_(loc, combo)
                            self.hero:FadeOut(0.2, callback)
                        end)
                    end)
                end
            end

            funcChain:PushFunc(function(callback)
                targetPos = self.troopDisplay:GetAvatarPosInFormation(self.hero)
                self:TransferHeroTo_(targetPos, callback)
            end)

            funcChain:Run(callback)
        end, {"first_att_over"})

    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerFeiHongHengJiang:TransferHeroTo_(targetPos, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        local effect = BattleHelper.CreateNodeByConfig(self.skillInfo.transfer, false)
        effect:SetPosSandbox(targetPos)
        BattleStage.AddNodeToSky(effect, true)
        BattleHelper.PlayNodeCreatedByConfig(effect, nil, nil, function()
            BattleStage.RemoveNodeFromSky(effect, true)
        end)


        self.hero:SetPosSandbox(targetPos)
        self.hero:FadeIn(0.1, callback)
    end)
    funcChain:PushDelay(0.1)

    funcChain:Run(callback)
end

function PlayerFeiHongHengJiang:DoFirstAttack_()
    for loc, actGroups in pairs(self.actGroupsByLoc) do
        self:PlayActGroupOfOneTroop_(actGroups[1])
    end
end

function PlayerFeiHongHengJiang:DoAdditionalAttack_(loc, combo)
    local enemyEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
    enemyEntity:PlayHittedBySkill(self.skillInfo.additionalAttackHitEffects, self.act.skillType, self.act.srcTroop)

    self:PlayActGroupOfOneTroop_(self.actGroupsByLoc[loc][2])

    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.COMBO)
    textNode:Show(enemyEntity:GetDisplay():GetShowTextPos(), combo, 1, nil, nil)
end

return PlayerFeiHongHengJiang
