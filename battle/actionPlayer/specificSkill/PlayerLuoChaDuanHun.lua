local PlayerLuoChaDuanHun = class("PlayerLuoChaDuanHun", BattleCls.CPlayerCommonSkill)

function PlayerLuoChaDuanHun:DoRun_()
    self.pushTargetPos = BattleHelper.GetPosByConfig(self.skillInfo.pushTargetPos, self.side)
    self.changeSpace = not BattleScheduler.battle:IsMacro()
    if self.changeSpace then
        self.pushTargetHeight = 1000
    else
        self.pushTargetHeight = 600
    end

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerLuoChaDuanHun:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["push_over"] = false
    self.stepConditions["throw_over"] = false
    self.stepConditions["att1_over"] = false
    self.stepConditions["drop_over"] = false
end

function PlayerLuoChaDuanHun:OnInfoEvent_(eventName, params, callback)
    if "PUSH_ENEMIES_TO_CENTER" == eventName then
        self:PushEnemiesToCenter_(function()
            self.stepConditions["push_over"] = true
            if nil ~= callback then callback() end
        end)
    
    elseif "THROW_ENEMIES_TO_SPACE" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:ThrowEnemiesToSpace_(function()
                self.stepConditions["throw_over"] = true
                if nil ~= callback then callback() end
            end)
        end, {"push_over"})

    elseif "ATTACK_STAGE_1" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:AttackStage1_(function()
                self.stepConditions["att1_over"] = true
                if nil ~= callback then callback() end
            end)
        end, {"throw_over"})

    elseif "DROP_ENEMIES_TO_EARTH" == eventName then
       self:CheckAndRunFuncByConditions_(function()
            self:DropEnemiesToEarth_(function()
                self.stepConditions["drop_over"] = true
                if nil ~= callback then callback() end
            end)
        end, {"att1_over"})

    elseif "ATTACK_STAGE_2" == eventName then
        self:CheckAndRunFuncByConditions_(function()
            self:AttackStage2_(callback)
        end, {"drop_over"})
    
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerLuoChaDuanHun:PushEnemiesToCenter_(callback)
    local enemiesPushNum = 0
    local function OnEnemyPushed()
        enemiesPushNum = enemiesPushNum + 1
        if enemiesPushNum == #self.enemyLocs then
            if nil ~= callback then callback() end
        end
    end

    local flyWheel, column, pushToPos
    for _, loc in pairs(self.enemyLocs) do
        local targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)

        flyWheel = BattleCls.CEffFlyWheel.new()
        column = BattleConfig.ConverLoc2MiniLoc(BattleConfig.GetColumn(loc))

        if 1 == column then
            flyWheel:Init(0.4)
        elseif 2 == column then
            flyWheel:Init(0)
        elseif 3 == column then
            flyWheel:Init(-0.4)
        end

        flyWheel:Fly(self.hero:GetWorldPosSandbox(), 50, targetTroop:GetWorldPosSandbox(), BattleConfig.Troop.TROOP_HEIGHT, function()
            pushToPos = cc.pAdd(targetTroop:GetWorldPosSandbox(), cc.pMul(cc.pSub(self.pushTargetPos, targetTroop:GetWorldPosSandbox()), 0.8))
            targetTroop:MoveInSandbox(pushToPos, 0.1, nil, nil, false, OnEnemyPushed)
        end)
    end
end

function PlayerLuoChaDuanHun:ThrowEnemiesToSpace_(callback)
    local function DoThrow()
        local hitEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.throwEffects.hit, false)
        BattleStage.AddNodeToSky(hitEffect, true)
        hitEffect:SetPosSandbox(self.pushTargetPos)
        BattleHelper.PlayNodeCreatedByConfig(hitEffect, nil, nil, BattleStage.RemoveNodeFromSky, effect, true)

        local flyWheelEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.throwEffects.flyWheelUp, false)
        BattleStage.AddNodeToSky(flyWheelEffect, true)
        flyWheelEffect:SetPosSandbox(self.pushTargetPos)
        BattleHelper.PlayNodeCreatedByConfig(flyWheelEffect, nil, nil, BattleStage.RemoveNodeFromSky, effect, true)

        local enemiesThrowedNum = 0
        local function OnEnemyThrowed()
            enemiesThrowedNum = enemiesThrowedNum + 1
            if enemiesThrowedNum == #self.enemyLocs then
                if nil ~= callback then callback() end
            end 
        end

        for _, loc in pairs(self.enemyLocs) do
            local targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)
            targetTroop:GetDisplay():ChangeHeight(self.pushTargetHeight, 0.3, "DoEaseOut", {3}, OnEnemyThrowed)
        end

        if self.changeSpace then
            local function HideOthers()
                for _, targetTroop in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
                    if not table.indexof(self.enemyLocs, targetTroop:GetLoc()) then
                        targetTroop:GetDisplay():FadeOut(0.6)
                    end
                end
            end

            local function ChangeSpace()
                local node = display.newModule()
                node:SetFileInfo("Data/Art/UI_new/bg/drawcard.module")
                node:SetModule("drawcard")
                node:SetAnchorPoint(cc.p(0.5, 0.5))
                local bg = BattleStage.ChangeBG(node, 1.3 * wolf.SystemData:GetDefaultScreenH() / node:GetRect().h, false, 0.3)

                BattleStage.FocusCamera(cc.pSub(self.pushTargetPos, BattleStage.GetCamera().lookAt), self.pushTargetHeight + 150, BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.2, nil, false)
                bg:SetPosSandbox(self.pushTargetPos)
            end

            DelayCallMgr.DelayCall(HideOthers, 0.3)
            DelayCallMgr.DelayCall(ChangeSpace, 0.3)
        end
    end

    self.hero:PlayEffectsByConfig(self.skillInfo.throwEffects.attack, self.side, BattleConstants.TROOP_LOC_NONE, DoThrow)
end

function PlayerLuoChaDuanHun:AttackStage1_(callback)
    local flyWheelsAttackingEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.attackEffects.flyWheelsAttacking, false)
    BattleStage.AddNodeToSky(flyWheelsAttackingEffect, true)
    flyWheelsAttackingEffect:SetPosSandbox(self.pushTargetPos)
    flyWheelsAttackingEffect:SetHeight(self.pushTargetHeight + BattleConfig.Troop.TROOP_HEIGHT)
    BattleHelper.PlayNodeCreatedByConfig(flyWheelsAttackingEffect, function(eventName) self:OnInfoEvent_(eventName) end)

    if nil ~= callback then callback() end
end

function PlayerLuoChaDuanHun:DropEnemiesToEarth_(callback)
    if self.changeSpace then
        local function ShowOthers()
            for _, targetTroop in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
                if not table.indexof(self.enemyLocs, targetTroop:GetLoc()) then
                    targetTroop:GetDisplay():FadeIn(0.6)
                end
            end
        end
    
        local function BackToEarth()
            BattleStage.RestoreBG(0.4)
            if BattleConstants.Side.ATT == self.side then
                BattleStage.FocusCamera(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, 0, BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.2, nil, false)
            elseif BattleConstants.Side.DEF == self.side then
                BattleStage.FocusCamera(cc.p(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.x, -BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.y), 0,
                                        SKILL_FOCUS_SIDE_SCALE, 0.2, nil, false)
            end
        end
    
        DelayCallMgr.DelayCall(ShowOthers, 0.3)
        DelayCallMgr.DelayCall(BackToEarth, 0.3)
    end

    local enemiesDroppedNum = 0
    local function OnEnemyDropped()
        enemiesDroppedNum = enemiesDroppedNum + 1
        if enemiesDroppedNum == #self.enemyLocs then
            if nil ~= callback then callback() end
        end 
    end

    for _, loc in pairs(self.enemyLocs) do
        local targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)
        targetTroop:GetDisplay():ChangeHeight(0, 0.4, "DoEaseIn", {3}, OnEnemyDropped)
    end
end

function PlayerLuoChaDuanHun:AttackStage2_(callback)
    local function DoAttack()
        local targetTroop, dispTroop, originalPoses
        for _, loc in pairs(self.enemyLocs) do
            targetTroop = BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc)
            dispTroop = targetTroop:GetDisplay()
            originalPoses = {}

            originalPoses[dispTroop:GetHero()] = dispTroop:GetHero():GetWorldPosSandbox()
            for _, soldier in pairs(dispTroop:GetSoldiers()) do
                originalPoses[soldier] = soldier:GetWorldPosSandbox()
            end

            targetTroop:SetPosSandbox(BattleConfig.GetTroopPos(loc))

            dispTroop:GetHero():SetWorldPosSandbox(originalPoses[dispTroop:GetHero()])
            for _, soldier in pairs(dispTroop:GetSoldiers()) do
                soldier:SetWorldPosSandbox(originalPoses[soldier])
            end
        end 

        local ultimateAttackingEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.attackEffects.ultimateAttacking, false)
        BattleStage.AddNodeToSky(ultimateAttackingEffect, true)
        ultimateAttackingEffect:SetPosSandbox(self.pushTargetPos)
        BattleHelper.PlayNodeCreatedByConfig(ultimateAttackingEffect, function(eventName, params, callback)
            self:OnInfoEvent_(eventName, params, callback)
        end, nil, callback)
    end

    local flyWheelEffect = BattleHelper.CreateNodeByConfig(self.skillInfo.attackEffects.flyWheelDown, false)
    BattleStage.AddNodeToSky(flyWheelEffect, true)
    flyWheelEffect:SetPosSandbox(self.pushTargetPos)
    BattleHelper.PlayNodeCreatedByConfig(flyWheelEffect, nil, nil, function()
        BattleStage.RemoveNodeFromSky(flyWheelEffect, true)

        DoAttack()
    end)
end

return PlayerLuoChaDuanHun