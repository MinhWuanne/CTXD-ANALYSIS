local DispTroop = class("DispTroop", BattleCls.CDispTroopBase)



function DispTroop:Init(owner, heroActionPath, soldierActionPath, heroClass, soldierClass)
    local HeroClass = 
    {
        ["xuchu"] = BattleCls.CDispXuChu,
        ["zhangfei"] = BattleCls.CDispZhangFei,
        ["zhugeliang"] = BattleCls.CDispZhuGeLiang,
        ["lvbu"] =  BattleCls.CDispLvBu,
    }

    BattleCls.CDispTroopBase.Init(self, owner, heroActionPath, soldierActionPath, true, heroClass or HeroClass[owner:GetData().heroPic], soldierClass)
    self:SetAutoCreateAndDisposeLayers(false)

    self.showTextNodeOnHero = false

    self.TEXT_DELTA_POS = cc.p(0, 80)

    self.selectedAsUltimateSkillTarget = false
end

function DispTroop:Dispose()
    self:SelectAsUltimateSkillTarget(false)

    self:StopDodgeShake_(true)
    self:StopEvadeShake_(true)

    self.showTextNodeOnHero = nil

    self.TEXT_DELTA_POS = nil

    self.selectedAsUltimateSkillTarget = nil

    BattleCls.CDispTroopBase.Dispose(self)
end

------------------------------------------------

function DispTroop:SetPosSandbox(pos)
    self:StopDodgeShake_(false)
    self:StopEvadeShake_(false)

    BattleCls.CDispTroopBase.SetPosSandbox(self, pos)
end

function DispTroop:SetWorldPosSandbox(pos)
    self:StopDodgeShake_(false)
    self:StopEvadeShake_(false)

    BattleCls.CDispTroopBase.SetWorldPosSandbox(self, pos)
end

function DispTroop:MoveInSandbox(targetPos, duration, ease, easeParams, callback, ...)
    self:StopDodgeShake_(false)
    self:StopEvadeShake_(false)

    BattleCls.CDispTroopBase.MoveInSandbox(self, targetPos, duration, ease, easeParams, callback, ...)
end

------------------------------------------------

function DispTroop:PrepareSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onInfoEventFunc, callback)
    local function RunHero(callback)
        self.hero:PrepareSkill(skillInfo, skillType, function()
            BattleHelper.Trace("DispTroop:PrepareSkill_RunHero", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end)
    end
    local function RunConfig(callback)
        self:RunSkillConfig_(skillInfo.prepare or {}, friendLocs, enemyLocs, BattleHelper.CalcEnemyTargetLoc(targetSelectType, enemyLocs), onInfoEventFunc, function()
            BattleHelper.Trace("DispTroop:PrepareSkill_RunConfig", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({RunHero}, {RunConfig})
    funcChain:Run(function()
        BattleHelper.Trace("DispTroop:PrepareSkill", nil, BattleConstants.LogLevel.VERBOSE)
        if nil ~= callback then callback() end
    end)
end

function DispTroop:ReleaseSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onReleasingFunc, onInfoEventFunc, callback)
    local targetLoc = BattleHelper.CalcEnemyTargetLoc(targetSelectType, enemyLocs)

    local function RunHero(callback)
        self.hero:ReleaseSkill(skillInfo, skillType, enemyLocs[1] or BattleConstants.TROOP_LOC_NONE, onReleasingFunc, function()
            BattleHelper.Trace("DispTroop:ReleaseSkill_RunHero", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end)
    end
    local function RunConfig(callback)
        self:RunSkillConfig_(skillInfo.release or {}, friendLocs, enemyLocs, targetLoc, onInfoEventFunc, function()
            BattleHelper.Trace("DispTroop:ReleaseSkill_RunConfig", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({RunHero}, {RunConfig})
    funcChain:Run(function()
        BattleHelper.Trace("DispTroop:ReleaseSkill", nil, BattleConstants.LogLevel.VERBOSE)
        if nil ~= callback then callback() end
    end)
end

function DispTroop:FinishSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onInfoEventFunc, callback)
    local function RunHero(callback)
        self.hero:FinishSkill(skillInfo, skillType, function()
            BattleHelper.Trace("DispTroop:FinishSkill_RunHero", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end)
    end

    local function RunConfig(callback)
        self:RunSkillConfig_(skillInfo.finish or {}, friendLocs, enemyLocs, BattleHelper.CalcEnemyTargetLoc(targetSelectType, enemyLocs), onInfoEventFunc, function()
            BattleHelper.Trace("DispTroop:FinishSkill_RunConfig", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end)
    end

    local function HeroBackToTroop(callback)
        local function OnArrived()
            self:AvatarInFormation(self.hero)
            BattleHelper.Trace("DispTroop:FinishSkill_HeroBackToTroop", nil, BattleConstants.LogLevel.VERBOSE)
            if nil ~= callback then callback() end
        end

        local targetPos = self:GetAvatarPosInFormation(self.hero)

        if nil == skillInfo.moveAfterSkilling then
            self.hero:SetPosSandbox(targetPos)
            OnArrived()
        
        else
            local duration
            if skillInfo.moveAfterSkilling.speed then
                duration = cc.pGetLength(targetPos, self.hero:GetPosSandbox()) / skillInfo.moveAfterSkilling.speed
            else
                duration = skillInfo.moveAfterSkilling.duration or 0.2
            end

            self.hero:PlayMove(targetPos, duration, skillInfo.moveAfterSkilling.ease, skillInfo.moveAfterSkilling.easeParams, true, false, OnArrived)
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(RunConfig)
    if BattleConstants.SkillReleaseType.MOVE == skillInfo.releaseType then
        funcChain:PushFuncsCallbackLast({HeroBackToTroop}, {RunHero})
    else
        funcChain:PushFunc(RunHero)
    end
    
    funcChain:Run(function()
        BattleHelper.Trace("DispTroop:FinishSkill", nil, BattleConstants.LogLevel.VERBOSE)
        if nil ~= callback then callback() end
    end)
end

------------------------------------------------

function DispTroop:PlayHittedBySkill(hitEffects, skillType, attackerLoc, onInfoEventFunc, callback)
    if nil == hitEffects then
        if nil ~= callback then
            callback()
        end
        return
    end
    self:PlayEffectsForPartsByConfig(hitEffects, attackerLoc, onInfoEventFunc, callback)
end

------------------------------------------------

function DispTroop:Hurt(damage, crit, extraDamage, die, specialEffects, attackerPos, hittedParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    local execute = die and specialEffects and (false ~= table.indexof(specialEffects, BattleConstants.HitSkillInfo.EXECUTE))
    assert("function"~= type(dieParams))
    if execute then
        local executeText = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.EXECUTED)
        executeText:Show(self:GetShowTextPos(), 1, nil, nil)
    end
    
    if not execute and damage > 0 then
        if damage - extraDamage > 0 then
            local double = (specialEffects and table.indexof(specialEffects, BattleConstants.HitEquipInfo.WUSHUANG))
            
            local damageText = nil
            if crit or double then
                damageText = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.HURT_CRITICAL)
                damageText:Show(self:GetShowTextPos(), damage - extraDamage, crit, double, 1, nil, nil)
            else
                damageText = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.HURT)
                damageText:Show(self:GetShowTextPos(), damage - extraDamage, 2, self:GetShowTextOwner(), nil)
            end  
        end

        if extraDamage > 0 then
            local extraDamageText = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.HURT_EXTRA_DAMAGE)
            extraDamageText:Show(self:GetShowTextPos(), extraDamage, 2, self:GetShowTextOwner(), nil)
        end
    end

    if specialEffects and table.indexof(specialEffects, BattleConstants.HitSkillInfo.FORCR_ATTACK) then
        local forceAttackText = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.FORCE_ATTACK)
        forceAttackText:Show(self:GetShowTextPos(), 2, self:GetShowTextOwner(), nil)
    end
    
    BattleCls.CDispTroopBase.Hurt(self, damage, crit, extraDamage, die, specialEffects, attackerPos, hittedParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
end

function DispTroop:ReduceDamage(damage, damageType, specialEffects, absorbed, callback)
    if specialEffects and table.indexof(specialEffects, BattleConstants.HitEquipInfo.GUARD) then
        self:PlayEffectsForPartsByConfig(SkillEffectTable.specialEffects[BattleConstants.HitEquipInfo.GUARD])
    end

    local textNode
    if absorbed then
        textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.ABSORB)
    else
        textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.REDUCE_DAMAGE)
    end
    textNode:Show(self:GetShowTextPos(), damage, 2, self:GetShowTextOwner())

    BattleCls.CDispTroopBase.Hurt(self, 0, false, 0, false, nil, nil, {}, {}, callback)
end

function DispTroop:Recover(recover, revive, callback)
    if recover > 0 then
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.RECOVER)
        textNode:Show(self:GetShowTextPos(), recover, 2, self:GetShowTextOwner())
    end

    BattleCls.CDispTroopBase.Recover(self, recover, revive, callback)
end

function DispTroop:ResistDamageForOther(troopEntity, firstOfMulti, callback)
    if nil ~= callback then callback() end
end

function DispTroop:Dodge(callback)
    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.DODGE)
    textNode:Show(self:GetShowTextPos(), 2, self:GetShowTextOwner(), nil)

    if nil ~= self.moveAction then
        if nil ~= callback then callback() end
        return
    end

    self:StopDodgeShake_(false)
    
    local shakeCount = 2
    local shakes = {}
    local shake1 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.05), cc.p(20, 0))
    local shake2 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.05), cc.p(-40, 0))
    table.insert(shakes, shake1)
    table.insert(shakes, shake2)
    for i = 2, shakeCount do
        local shake1 = shake2:Reverse()
        local shake2 = shake2:Clone()
        table.insert(shakes, shake1)
        table.insert(shakes, shake2)
    end
    local shake3 = shake1:Clone()
    table.insert(shakes, shake3)
    
    local curPos = self:GetPosSandbox()
    
    self.dodgeShake = wolf.DoSequence:Create(unpack(shakes))
    
    self:RunAction(self.dodgeShake, {BattleConstants.WolfActionType.POS}, function()
        self.dodgeShake = nil
        self:SetPosSandbox(curPos)
        if nil ~= callback then callback() end
    end)
end

function DispTroop:StopDodgeShake_(blockDodgeOverCallback)
    if nil ~= self.dodgeShake then
        self:StopAction(self.dodgeShake, {BattleConstants.WolfActionType.POS}, blockDodgeOverCallback)
    end
    self.dodgeShake = nil
end

function DispTroop:Evade(callback)
    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.EVADE)
    textNode:Show(self:GetShowTextPos(), 2, self:GetShowTextOwner(), nil)

    if nil ~= self.moveAction then
        if nil ~= callback then callback() end
        return
    end

    self:StopEvadeShake_(false)
    
    local shakeCount = 2
    local shakes = {}
    -- local shake1 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.05), cc.p(20, 0))
    -- local shake2 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.05), cc.p(-40, 0))
    -- table.insert(shakes, shake1)
    -- table.insert(shakes, shake2)
    -- for i = 2, shakeCount do
    --     local shake1 = shake2:Reverse()
    --     local shake2 = shake2:Clone()
    --     table.insert(shakes, shake1)
    --     table.insert(shakes, shake2)
    -- end
    -- local shake3 = shake1:Clone()
    -- table.insert(shakes, shake3)

    local evade1 = wolf.DoMoveBy:Create(BattleHelper.GetDoActionDuration(0.05), cc.p(-40, -40))
    local delay = wolf.DoDelayTime:Create(0.3)
    local evade2 = evade1:Reverse()
    table.insert(shakes, evade1)
    table.insert(shakes, delay)
    table.insert(shakes, evade2)
    
    local curPos = self:GetPosSandbox()
    
    self.evadeShake = wolf.DoSequence:Create(unpack(shakes))
    
    self:RunAction(self.evadeShake, {BattleConstants.WolfActionType.POS}, function()
        self.evadeShake = nil
        self:SetPosSandbox(curPos)
        if nil ~= callback then callback() end
    end)
end

function DispTroop:StopEvadeShake_(blockDodgeOverCallback)
    if nil ~= self.evadeShake then
        self:StopAction(self.evadeShake, {BattleConstants.WolfActionType.POS}, blockDodgeOverCallback)
    end
    self.evadeShake = nil
end

function DispTroop:Miss(callback)
    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.MISS)
    textNode:Show(self:GetShowTextPos(), 2, self:GetShowTextOwner(), nil)

    if nil ~= callback then
        DelayCallMgr.DelayCall(callback, 0.2)
    end
end

function DispTroop:GemDamage(callback)
    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.GEM_DAMAGE)
    textNode:Show(self:GetShowTextPos(), 2, self:GetShowTextOwner(), nil)

    if nil ~= callback then
        DelayCallMgr.DelayCall(callback, 0.2)
    end
end

function DispTroop:ChangeSP(deltaSP, troopKilledLoc, callback)
    if nil ~= callback then callback() end
end

function DispTroop:EnterUltimateSkillCasting(callback)
    self.hero:EnterUltimateSkillCasting(callback)
end

function DispTroop:QuitUltimateSkillCasting(interrupted, callback)
    if true == interrupted then
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.ULTIMATE_SKILL_CASTING_INTERRUPTED)
        textNode:Show(self:GetShowTextPos(), 2, self:GetShowTextOwner(), nil)
    end

    self.hero:QuitUltimateSkillCasting(interrupted, callback)
end

---------------------------------------------------------

function DispTroop:SelectAsUltimateSkillTarget(select)
    if select == self.selectedAsUltimateSkillTarget then return end
    
    if true == select then
        local node = display.newFrame()
        node:SetFileInfo("Data/Art/UI_new/scene_battle_fight.plist")
        node:SetFrame("zhandou_miaozhun")

        self.uiSelectedAsUltimateSkillTarget = BattleCls.CBattlefieldDisplay.new()
        self.uiSelectedAsUltimateSkillTarget:Init(node, "ultimate_skill_target")
        self.uiSelectedAsUltimateSkillTarget:SetHeight(BattleConfig.Troop.TROOP_HEIGHT + 50)
        self.uiSelectedAsUltimateSkillTarget:SetScaleSandbox(cc.p(0.5, 0.5))
        self.uiSelectedAsUltimateSkillTarget.scalePerspectiveEnabled = false

        self:AddBoundEffectToUpper(self.uiSelectedAsUltimateSkillTarget, true)
    else
        self:RemoveBoundEffectFromUpper(self.uiSelectedAsUltimateSkillTarget, true)
        self.uiSelectedAsUltimateSkillTarget = nil
    end

    self.selectedAsUltimateSkillTarget = select
end

---------------------------------------------------------

function DispTroop:SelectedAsTarget(callback)
    self:PlayEffectsForPartsByConfig(SkillEffectTable.selectedAsTarget, BattleConstants.TROOP_LOC_NONE, nil, callback)
end

---------------------------------------------------------

-- support hero, troop and soldiers
function DispTroop:PlayEffectsForPartsByConfig(config, targetLoc, onInfoEventFunc, callback)
    local function PlayOnTroop(callback)
        if nil ~= config.troop then
            self:PlayEffectsByConfig(config.troop, self:GetSide(), targetLoc, onInfoEventFunc, {loc = self:GetLoc()}, callback)
            BattleHelper.RunOperationsByConfig(self, config.troop.operations or {})
        else
            if nil ~= callback then callback() end
        end
    end

    local function PlayOnHero(callback)
        if nil ~= config.hero then
            self.hero:PlayEffectsByConfig(config.hero, self:GetSide(), targetLoc, onInfoEventFunc, {loc = self:GetLoc()}, callback)
            BattleHelper.RunOperationsByConfig(self.hero, config.hero.operations or {})
        else
            if nil ~= callback then callback() end
        end
    end

    local function PlayOnSoldiers(callback)
        if nil ~= config.soldiers then
            for _, soldier in pairs(self.soldiers) do
                soldier:PlayEffectsByConfig(config.soldiers, self:GetSide(), targetLoc, onInfoEventFunc, {loc = self:GetLoc()}, callback)
--                BattleHelper.RunOperationsByConfig(soldier, config.soldiers.operations or {})

                callback = nil
            end
        else
            if nil ~= callback then callback() end
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({PlayOnTroop}, {PlayOnHero}, {PlayOnSoldiers})
    funcChain:Run(callback)
end

function DispTroop:RunSkillConfig_(config, friendLocs, enemyLocs, targetLoc, onInfoEventFunc, callback)
    local function PlayEffectsOfMe(callback)
        self:PlayEffectsForPartsByConfig(config.effectsOnMe or {}, targetLoc, onInfoEventFunc, callback)
    end

    local function PlayEffectsOfSkyAndGround(callback)
        local effectNum = 0
        local effectFinishedNum = 0

        local function OnEffectPlayFinished(node, layer)
            effectFinishedNum = effectFinishedNum + 1
    
            if BattleConstants.EffectLayer.UPPER == layer then
                BattleStage.RemoveNodeFromSky(node, true)
            elseif BattleConstants.EffectLayer.LOWER == layer then
                BattleStage.RemoveNodeFromGround(node, true)
            elseif BattleConstants.EffectLayer.UNIT_LAYER == layer then
                BattleStage.RemoveNodeFromUnitLayer(node, true)
            end

            if effectFinishedNum == effectNum then
                if nil ~= callback then callback() end
            end
        end

        local node = nil

        local mySide = self:GetSide()

        if nil ~= config.effectsInSky then
            for _, effectInfo in pairs(config.effectsInSky) do
                if nil == effectInfo.side or mySide == effectInfo.side then
                    effectNum = effectNum + 1
                    DelayCallMgr.DelayCall(function()
                        node = BattleHelper.CreateNodeByConfig(effectInfo, false, mySide, targetLoc)
                        BattleStage.AddNodeToSky(node, true)
                        BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, {}, OnEffectPlayFinished, BattleConstants.EffectLayer.UPPER)
                    end, effectInfo.delay or 0)
                end
            end
        end

        if nil ~= config.effectsOnGround then
            for _, effectInfo in pairs(config.effectsOnGround) do
                if nil == effectInfo.side or mySide == effectInfo.side then
                    effectNum = effectNum + 1
                    DelayCallMgr.DelayCall(function()
                        node = BattleHelper.CreateNodeByConfig(effectInfo, false, mySide, targetLoc)
                        BattleStage.AddNodeToGround(node, true)
                        BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, {}, OnEffectPlayFinished, BattleConstants.EffectLayer.LOWER)
                    end, effectInfo.delay or 0)
                end
            end
        end

        if nil ~= config.effectsInUnitLayer then
            for _, effectInfo in pairs(config.effectsInUnitLayer) do
                if nil == effectInfo.side or mySide == effectInfo.side then
                    effectNum = effectNum + 1
                    DelayCallMgr.DelayCall(function()
                        node = BattleHelper.CreateNodeByConfig(effectInfo, false, mySide, targetLoc)
                        BattleStage.AddNodeToUnitLayer(node, true)
                        BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, {}, OnEffectPlayFinished, BattleConstants.EffectLayer.UNIT_LAYER)
                    end, effectInfo.delay or 0)
                end
            end
        end

        if effectNum <= 0 then
            if nil ~= callback then callback() end
        end
    end

    local function PlayEffectsOfFriends(callback)
        local troopNum = #friendLocs
        if 0 == troopNum or nil == config.effectsOnFriend then
            if nil ~= callback then callback() end
            return
        end

        local troopNumEffectFinished = 0
        local function OnOneTroopEffectsFinished()
            troopNumEffectFinished = troopNumEffectFinished + 1
            if troopNumEffectFinished >= troopNum then
                if nil ~= callback then callback() end
            end
        end

        local delay = nil
        local displayTroop = nil
        for _, loc in pairs(friendLocs) do
            displayTroop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc):GetDisplay()
            delay = BattleHelper.GetDelayForTroop(loc, config.effectsOnFriendDelay, config.effectsOnFriendSequence)
            DelayCallMgr.DelayCall(BattleCls.CDispTroop.PlayEffectsForPartsByConfig, delay, displayTroop, config.effectsOnFriend, targetLoc, onInfoEventFunc, OnOneTroopEffectsFinished)
        end
    end

    local function PlayEffectsOfEnemies(callback)
        local troopNum = #enemyLocs
        if 0 == troopNum or nil == config.effectsOnEnemy then
            if nil ~= callback then callback() end
            return
        end

        local troopNumEffectFinished = 0
        local function OnOneTroopEffectsFinished()
            troopNumEffectFinished = troopNumEffectFinished + 1
            if troopNumEffectFinished >= troopNum then
                if nil ~= callback then callback() end
            end
        end

        local delay = nil
        local displayTroop = nil
        for _, loc in pairs(enemyLocs) do
            displayTroop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc):GetDisplay()
            delay = BattleHelper.GetDelayForTroop(loc, config.effectsOnEnemyDelay, config.effectsOnEnemySequence)
            DelayCallMgr.DelayCall(BattleCls.CDispTroop.PlayEffectsForPartsByConfig, delay, displayTroop, config.effectsOnEnemy, targetLoc, onInfoEventFunc, OnOneTroopEffectsFinished)
        end
    end

    local function MoveHeros(callback)
        local function MoveOnce(moveInfo, callback)
            local function DoMoveOnce()
                local targetPos = BattleHelper.GetPosByConfig(moveInfo.pos, self:GetSide(), targetLoc)
                if "by" == moveInfo.type then
                    targetPos = cc.pAdd(self.hero:GetPosSandbox(), targetPos)
                end

                local duration
                if moveInfo.speed then
                    duration = cc.pGetLength(targetPos, self.hero:GetPosSandbox()) / moveInfo.speed
                else
                    duration = moveInfo.duration or 0.2
                end

                if moveInfo.actionStreak then
                    self.hero:SetActionStreakEnabled(true, moveInfo.actionStreak.deltaDist, moveInfo.actionStreak.color, moveInfo.actionStreak.alpha, moveInfo.actionStreak.fadeOutDuration)
                end

                local function OnMoveFinished()
                    if moveInfo.actionStreak then
                        self.hero:SetActionStreakEnabled(false)
                    end

                    if nil ~= callback then callback() end
                end

                if true == moveInfo.action then
                    self.hero:PlayMove(targetPos, duration, moveInfo.ease, moveInfo.easeParams, true, moveInfo.skillMove or false, OnMoveFinished)
                else
                    self.hero:MoveInSandbox(targetPos, duration, moveInfo.ease, moveInfo.easeParams, OnMoveFinished)
                end

                if nil ~= moveInfo.jump then
                   self.hero:Jump(moveInfo.jump, duration)
                end
            end

            DelayCallMgr.DelayCall(DoMoveOnce, moveInfo.delay or 0)
        end

        local funcChain = FuncChainMgr.GetFuncChain()
        local funcs = {}

        for i, moveInfo in pairs(config.heroMoves or {}) do
            if nil == moveInfo.side or self:GetSide() == moveInfo.side then
                table.insert(funcs, {MoveOnce, moveInfo})
            end
        end

        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    end

    local function RunEnvents(callback)
        if nil ~= onInfoEventFunc and nil ~= config.events then
            BattleHelper.RunEventsByConfig(self, config.events, onInfoEventFunc, {["troop"] = self:GetLoc()}, callback)
        else
            if nil ~= callback then callback() end
        end
    end

    local function RunOperations(callback)
        if nil ~= config.operations then
            BattleHelper.RunOperationsByConfig(self, config.operations)
        end
        if nil ~= callback then callback() end
    end
    
    local function WaitSkillMinDuration(callback)
        DelayCallMgr.DelayCall(function()
            if nil ~= callback then callback() end
        end, config.minDuration or 0)
    end

    PlayEffectsOfSkyAndGround()
    RunOperations()

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({PlayEffectsOfMe}, {PlayEffectsOfFriends}, {PlayEffectsOfEnemies}, {MoveHeros}, {RunEnvents}, {WaitSkillMinDuration})
    funcChain:Run(callback)
end

---------------------------------------------------------

function DispTroop:GetShowTextPos()
    if not self.owner:GetData().isSoldierTroop and self.showTextNodeOnHero then
        return self.hero:GetShowTextPos()
    else
        return cc.pAdd(self:GetPosScreen(), self.TEXT_DELTA_POS)
    end
end

function DispTroop:GetShowTextOwner()
    if not self.owner:GetData().isSoldierTroop and self.showTextNodeOnHero then
        return self.hero
    else
        return self
    end
end

---------------------------------------------------------

function DispTroop:UpdateFormation(moveImmediately, callback)
    local newFormation = BattleConfig.GetTroopFormation(self.owner:GetData().type, self.owner:GetFormationType(), self:GetSide())
    
    if newFormation == self.formation then
        if nil ~= callback then callback() end

    else
        self.formation = newFormation

        if moveImmediately then
            local funcChain = FuncChainMgr.GetFuncChain()

            local moveFuncs = {}

            if BattleMgr.IStateIdle == self.hero.stateMachine:GetCurState() or BattleMgr.IStateMove == self.hero.stateMachine:GetCurState() then
                table.insert(moveFuncs, {function(callback)
                    self.hero:PlayMove(self:GetAvatarPosInFormation(self.hero), -1, nil, nil, true, false, callback)
                end})
            end
            for _, soldier in pairs(self.soldiers) do
                if BattleMgr.IStateIdle == soldier.stateMachine:GetCurState() or BattleMgr.IStateMove == soldier.stateMachine:GetCurState() then
                    table.insert(moveFuncs, {function(callback)
                        soldier:PlayMove(self:GetAvatarPosInFormation(soldier), -1, nil, nil, true, false, callback)
                    end})
                end
            end

            funcChain:PushFuncsCallbackLast(unpack(moveFuncs))
            funcChain:Run(callback)
        
        else
            if nil ~= callback then callback() end
        end
    end
end

return DispTroop