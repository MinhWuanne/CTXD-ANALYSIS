local EntityTroop = class("EntityTroop", BattleCls.CEntityTroopBase)

function EntityTroop:Init(troop, troopDisplayClass)
    BattleCls.CEntityTroopBase.Init(self, troop, troopDisplayClass or BattleCls.CDispTroop)

    self:InitUI_()
    self:InitSensor_()
    self.showUIAlways = false

    self.buffStatus = {}
    self.buffStatusPlayers = {}
    self.buffAttrPlayers = {}
    self.buffLinkingPlayers = {}
    self.buffCmdInfoQueue = {}

    self.skillResLoading = false
    self.skillResLoaded = false
    self.skillResWaitingFuncs = {}
    if self.troop.skillInfo.id then
        self:PreLoadSkillRes()
    end

    self.watchingSolo = false

    self.killingTroopsSP = 0

    self:InitUltimateCasting_()

    BattleHelper.Trace("Troop Inited: " .. self.troop.heroName .. " At Location " .. tostring(self:GetLoc()))
end

function EntityTroop:InitBuffsStatus()
    for _, buff in pairs(self.troop.buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if BattleConstants.BuffCmdType.STATUS == buffCmd.type then
                if nil == self.buffStatus[buffCmd.status] then
                    self.buffStatus[buffCmd.status] = 1

                    self.buffStatusPlayers[buffCmd.status] = BuffCmdPlayerFactory.CreatePlayer(self, buffCmd)
                    self.buffStatusPlayers[buffCmd.status]:WaitResReadyThenPlay(nil, false)
                else
                    self.buffStatus[buffCmd.status] = self.buffStatus[buffCmd.status] + 1
                    if nil ~= self.buffStatusPlayers[buffCmd.status].OnBuffStackChanged then
                        self.buffStatusPlayers[buffCmd.status]:OnBuffStackChanged()
                    end
                end
            end

            self.ui:AddBuffCmd(buffCmd)
        end
    end
end

function EntityTroop:InitBuffsLinkings()
    for _, buff in pairs(self.troop.buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if BattleConstants.BuffCmdType.LINKING == buffCmd.type then
                self.buffLinkingPlayers[buffCmd] = BuffCmdPlayerFactory.CreatePlayer(self, buffCmd)
                self.buffLinkingPlayers[buffCmd]:WaitResReadyThenPlay(nil, false)
            end

            self.ui:AddBuffCmd(buffCmd)
        end
    end
end

function EntityTroop:GetBuffStatusStack(status)
    return self.buffStatus[status] or 0
end

function EntityTroop:InitUI_()
    self.ui = BattleCls.CTroopUI.new()
    self.ui:Init(self)

    self:GetDisplay():AddChild(self.ui)

    self.ui:SetHeight(BattleConfig.Troop.TROOP_HEIGHT + 70)
end

function EntityTroop:InitSensor_()
    local node = wolf.UnitUIMgr:CreateUITemplate("battle_troop_sensor", true)
    node:NotReleaseByParent()
    self.seneor = BattleCls.CBattlefieldDisplay.new()
    self.seneor:Init(node, "troop sensor")
--    self.seneor:SetAlpha(0)
    
    self.display:AddChild(self.seneor)

    local btn = wolf.UnitUIMgr:GetUINode(node, "panel/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:OnSensorClick_()
    end)
end

function EntityTroop:OnSensorClick_()
    if not self.troop.dead then
        if self.ui:IsShow() then
            self.ui:Hide()
            self.showUIAlways = false
        else
            self.ui:ShowDetail()
            self.showUIAlways = true
        end
    end
end

function EntityTroop:InitUltimateCasting_()
    -- TODO
end

------------------------------------------------

function EntityTroop:PreLoadSkillRes(callback)
    if nil ~= self.freeSkillDelay then
        DelayCallMgr.CancelDelayCall(self.freeSkillDelay)
        self.freeSkillDelay = nil
    end

    if not self.skillResLoaded and not self.skillResLoading then
        self.skillResLoading = true

        BattleEffectResLoader.PreloadByEffectConfig(self:GetSkillInfo_(), function()
            self.skillResLoading = false
            self.skillResLoaded = true

            local callbacks = table.copy(self.skillResWaitingFuncs)
            self.skillResWaitingFuncs = {}
            for _, callback in pairs(callbacks) do
                callback()
            end
        end)
    
    elseif not self.skillResLoaded and self.skillResLoading then
        if nil ~= callback then
            table.insert(self.skillResWaitingFuncs, callback)
        end
    
    elseif self.skillResLoaded then
        if nil ~= callback then callback() end
    end
end

function EntityTroop:FreeSkillRes(delay, callback)
    if nil ~= self.freeSkillDelay then
        DelayCallMgr.CancelDelayCall(self.freeSkillDelay)
        self.freeSkillDelay = nil
    end

    local function DoFree()
        self.freeSkillDelay = nil

        if self.skillResLoading or self.skillResLoaded then
            BattleEffectResLoader.FreeByEffectConfig(self:GetSkillInfo_())

            self.skillResLoading = false
            self.skillResLoaded = false
        end

        if nil ~= callback then callback() end
    end
    
    if nil ~= delay and delay > 0 then
        self.freeSkillDelay = DelayCallMgr.DelayCall(DoFree, delay)
    else
        DoFree()
    end
end

------------------------------------------------

function EntityTroop:PreLoadSkillAction(skillType, skillId, callback)
    if not self:GetData().isSoldierTroop then
        local skillEffectConfig = self:GetSkillInfo_(skillType, skillId)
    
        local actionSide
        if nil == skillEffectConfig.heroSkillActionSide then
            actionSide = self:GetSide()
        elseif BattleConstants.Side.ATT == skillEffectConfig.heroSkillActionSide then
            actionSide = self:GetSide()
        elseif BattleConstants.Side.DEF == skillEffectConfig.heroSkillActionSide then
            actionSide = 1 - self:GetSide()
        elseif BattleConstants.Side.BOTH == skillEffectConfig.heroSkillActionSide then
            actionSide = BattleConstants.Side.BOTH
        end
        
        BattleEffectResLoader.PreloadAction(self.display:GetHero().actionPath .. self.display:GetHero().actionFileName .. ".action", {side = actionSide}, callback)
    
    else
        if nil ~= callback then callback() end
    end
end

function EntityTroop:FreeSkillAction(skillType, skillId)
    if not self:GetData().isSoldierTroop then
        local skillEffectConfig = self:GetSkillInfo_(skillType, skillId)
    
        local actionSide
        if nil == skillEffectConfig.heroSkillActionSide then
            actionSide = self:GetSide()
        elseif BattleConstants.Side.ATT == skillEffectConfig.heroSkillActionSide then
            actionSide = self:GetSide()
        elseif BattleConstants.Side.DEF == skillEffectConfig.heroSkillActionSide then
            actionSide = 1 - self:GetSide()
        elseif BattleConstants.Side.BOTH == skillEffectConfig.heroSkillActionSide then
            actionSide = BattleConstants.Side.BOTH
        end
        
        BattleEffectResLoader.FreeAction(self.display:GetHero().actionPath .. self.display:GetHero().actionFileName .. ".action", {side = actionSide})
    end
end

------------------------------------------------

function EntityTroop:GetSkillInfo_(skillType, skillId)
    if nil == skillType then
        return BattleHelper.GetSkillInfo(self.troop.skillInfo.type, self.troop.skillInfo.id)
    else
        return BattleHelper.GetSkillInfo(skillType, skillId)
    end
end

------------------------------------------------

function EntityTroop:Dispose()
    self:DisposeSensor_()
    self:DisposeUI_()
    self.showUIAlways = nil

    self.buffStatus = nil
    for status, player in pairs(self.buffStatusPlayers) do
        player:Dispose()
    end
    self.buffStatusPlayers = nil
    for _, player in pairs(self.buffAttrPlayers) do
        player:Dispose()
    end
    self.buffAttrPlayers = nil
    for linkCmd, player in pairs(self.buffLinkingPlayers) do
        player:Dispose()
    end
    self.buffCmdInfoQueue = nil

    if self.skillResLoading or self.skillResLoaded then
        self:FreeSkillRes()
    end
    self.skillResLoading = nil
    self.skillResLoaded = nil
    self.skillResWaitingFuncs = nil

    self.watchingSolo = nil

    self.killingTroopsSP = nil

    BattleHelper.Trace("Troop Disposed: " .. self.troop.heroName .. " At Location " .. tostring(self:GetLoc()))

    BattleCls.CEntityTroopBase.Dispose(self)
end

function EntityTroop:DisposeSensor_()
    if nil == self.seneor then return end

    self.display:RemoveChild(self.seneor)
    self.seneor:Dispose()
    self.seneor = nil
end

function EntityTroop:DisposeUI_()
    self.display:RemoveChild(self.ui)
    self.ui:Dispose()
    self.ui = nil
end

function EntityTroop:Update(delta)
    BattleCls.CEntityTroopBase.Update(self, delta)

    if self.display.alphaUpdated then
        self.ui:SetAlpha(self.display:GetAlpha())
    end

    for status, buffPlayer in pairs(table.copy(self.buffStatusPlayers)) do
        buffPlayer:Update(delta)
    end
    for _, attrPlayer in pairs(table.copy(self.buffAttrPlayers)) do
        attrPlayer:Update(delta)
    end
    for linkCmd, linkPlayer in pairs(table.copy(self.buffLinkingPlayers)) do
        linkPlayer:Update(delta)
    end

    if self.buffCmdInfoQueue[1] and not self.buffCmdInfoQueue[1].started then
        self:PlayNextBuffCmd_()
    end
end

function EntityTroop:SetSkilling(skilling, skillType)
    self.display:SetSkilling(skilling, skillType)
end

------------------------------------------------

function EntityTroop:GetUI()
    return self.ui
end

------------------------------------------------

function EntityTroop:AddBuff(buff, buffCmdStartedFunc, buffCmdFinishedFunc)
    if self.troop:AddBuff(buff) then
        self:Dispatch(BattleConstants.EventType.TROOP_BUFF_ADDED, buff)

        for _, buffCmd in pairs(buff.buffCmds) do
            if BattleConstants.BuffCmdType.STATUS == buffCmd.type then
                if nil == self.buffStatus[buffCmd.status] then
                    self.buffStatus[buffCmd.status] = 0
                end
                self.buffStatus[buffCmd.status] = self.buffStatus[buffCmd.status] + 1
            end

            local info = {
                ["buffCmd"] = buffCmd,
                ["onStartedFunc"] = buffCmdStartedFunc,
                ["onFinishedFunc"] = buffCmdFinishedFunc,
                ["started"] = false
            }
            table.insert(self.buffCmdInfoQueue, info)

            self.ui:AddBuffCmd(buffCmd)
        end

        return true
    
    else
        return false
    end
end

function EntityTroop:RemoveBuff(uId, callback)
    local buff = self.troop:RemoveBuff(uId)
    if nil ~= buff then
        self:Dispatch(BattleConstants.EventType.TROOP_BUFF_REMOVED, buff)

        local funcs = {}
        local funcChain = FuncChainMgr.GetFuncChain()

        for _, buffCmd in pairs(buff.buffCmds) do
            if BattleConstants.BuffCmdType.STATUS == buffCmd.type then
                self.buffStatus[buffCmd.status] = self.buffStatus[buffCmd.status] - 1
                if 0 == self.buffStatus[buffCmd.status] then
                    if nil ~= self.buffStatusPlayers[buffCmd.status] then
                        table.insert(funcs, {function(callback)
                            self.buffStatusPlayers[buffCmd.status]:HideAndDispose(0.4, callback)
                            self.buffStatusPlayers[buffCmd.status] = nil
                        end})
                    end
                else
                    if  nil ~= self.buffStatusPlayers[buffCmd.status] and
                        nil ~= self.buffStatusPlayers[buffCmd.status].OnBuffStackChanged
                    then
                        table.insert(funcs, {function(callback)
                            self.buffStatusPlayers[buffCmd.status]:OnBuffStackChanged()
                            if nil ~= callback then callback() end
                        end})
                    end
                end

            elseif BattleConstants.BuffCmdType.ATTR == buffCmd.type then
                if nil ~= buffCmd.player and not buffCmd.player.resReady then
                    table.removebyvalue(self.buffAttrPlayers, buffCmd.player)
                    buffCmd.player:Dispose()
                    buffCmd.player = nil
                end
            
            elseif BattleConstants.BuffCmdType.LINKING == buffCmd.type then
                if nil ~= self.buffLinkingPlayers[buffCmd] then
                    table.insert(funcs, {function(callback)
                        self.buffLinkingPlayers[buffCmd]:HideAndDispose(0.4, callback)
                        self.buffLinkingPlayers[buffCmd] = nil
                    end})
                end
            end

            local info
            for i = 1, #self.buffCmdInfoQueue do
                info = self.buffCmdInfoQueue[i]

                if info.buffCmd == buffCmd then
                    table.remove(self.buffCmdInfoQueue, i)
                    
                    if nil ~= info.onStartedFunc then
                        info.onStartedFunc(buffCmd)
                        info.onStartedFunc = nil
                    end
                    if nil ~= info.finishDelayCall then
                        DelayCallMgr.CancelDelayCall(info.finishDelayCall)
                        info.finishDelayCall = nil
                    end
                    if nil ~= info.onFinishedFunc then
                        info.onFinishedFunc(buffCmd)
                        info.onFinishedFunc = nil
                    end
                    
                    break
                end
            end
            
            self.ui:RemoveBuffCmd(buffCmd)
        end

        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    
    else
        if nil ~= callback then callback() end
    end

    return buff
end

function EntityTroop:PlayNextBuffCmd_()
    local info = self.buffCmdInfoQueue[1]
    info.started = true

    local function OnPlayStart()
        if nil ~= info.onStartedFunc then
            info.onStartedFunc(info.buffCmd)
            info.onStartedFunc = nil
        end

        info.finishDelayCall = DelayCallMgr.DelayCall(function()
            info.finishDelayCall = nil
            table.remove(self.buffCmdInfoQueue, 1)

            if nil ~= info.onFinishedFunc then
                info.onFinishedFunc(info.buffCmd)
                info.onFinishedFunc = nil
            end
        end, 0.5)
    end

    if BattleConstants.BuffCmdType.STATUS == info.buffCmd.type then
        if nil == self.buffStatusPlayers[info.buffCmd.status] then
            self.buffStatusPlayers[info.buffCmd.status] = BuffCmdPlayerFactory.CreatePlayer(self, info.buffCmd)
            if nil ~= self.buffStatusPlayers[info.buffCmd.status].SetLanternStatue then
                self.buffStatusPlayers[info.buffCmd.status]:SetLanternStatue("playShow")
            end
            self.buffStatusPlayers[info.buffCmd.status]:WaitResReadyThenPlay(OnPlayStart, true)
        else
            if nil ~= self.buffStatusPlayers[info.buffCmd.status].SetLanternStatue then
                self.buffStatusPlayers[info.buffCmd.status]:SetLanternStatue("playShow")
            end
            assert(BattleConfig.CanStatusBuffCmdBeStacked(info.buffCmd.status), BattleConfig.ConverLoc2MiniLoc(self:GetLoc()) .. " " .. info.buffCmd.status)
            self.buffStatusPlayers[info.buffCmd.status]:PlayText()
            if nil ~= self.buffStatusPlayers[info.buffCmd.status].OnBuffStackChanged then
                self.buffStatusPlayers[info.buffCmd.status]:OnBuffStackChanged()
            end
            OnPlayStart()
        end

    elseif BattleConstants.BuffCmdType.ATTR == info.buffCmd.type then
        local buffCmdPlayer = BuffCmdPlayerFactory.CreatePlayer(self, info.buffCmd)
        table.insert(self.buffAttrPlayers, buffCmdPlayer)

        buffCmdPlayer:WaitResReadyThenPlay(OnPlayStart, function()
            table.removebyvalue(self.buffAttrPlayers, buffCmdPlayer)
            buffCmdPlayer:Dispose()
        end)
    
    elseif BattleConstants.BuffCmdType.LINKING == info.buffCmd.type then
        self.buffLinkingPlayers[info.buffCmd] = BuffCmdPlayerFactory.CreatePlayer(self, info.buffCmd)
        self.buffLinkingPlayers[info.buffCmd]:WaitResReadyThenPlay(OnPlayStart, true)
    end
end

------------------------------------------------

function EntityTroop:WaitEnterBattlefield()
    self.display:Hide()
    self.ui:Hide()
    self.ui:HideUltimateSkillCasting()
    self.seneor:Hide()

    if self.troop.showHero then
        self.display:GetHero():Hide()
    end

    self:SetPosSandbox(BattleConfig.GetTroopEnterFromPos(self:GetLoc()))
end

function EntityTroop:EnterBattlefield(callback)
    self.display:Show()
    self.display:SetAlpha(0)
    self.seneor:Show()

    if not self:GetData().isSoldierTroop and not self:GetData().showHero then
        self.ui:ShowName()
    end
    BattleScheduler.GetRound(BattleScheduler.roundIdxCur):AddEventListener(BattleConstants.EventType.ROUND_FINISHED, function()
        if not self.showUIAlways then
            self.ui:Hide()
        end
    end)

    self.display:FadeIn(0.4)

    local function OnMoveFinished()
        if true == self.troop.casting then
            self.ui:ShowUltimateSkillCasting()
        end

        local funcChain = FuncChainMgr.GetFuncChain()

        if self.troop.showHero then
            funcChain:PushFunc(function(callback)
                BattleScheduler.PushHeroShowQueue(self, callback)
            end)
        end

        if self.troop.bubble then
            funcChain:PushFunc(function(callback)
                BattleScheduler.PushHeroDialogQueue(self, self.troop.bubble, callback)
            end)
        end

        funcChain:Run(callback)
    end

    self:MoveInSandbox(BattleConfig.GetTroopPos(self:GetLoc()), -1, nil, nil, true, OnMoveFinished)
end

------------------------------------------------

function EntityTroop:MoveToMyPos(byChangingLoc, callback)
    if true == byChangingLoc and not self:GetData().isSoldierTroop then
        self.ui:ShowName()
        BattleScheduler.GetRound(BattleScheduler.roundIdxCur):AddEventListener(BattleConstants.EventType.ROUND_FINISHED, function()
            if not self.showUIAlways then
                self.ui:Hide()
            end
        end)
    end

    local function OnMoveFinished()
        DelayCallMgr.DelayCall(function()
            self.ui:Hide()
        end, 1)

        if nil ~= callback then callback() end
    end

    self:MoveInSandbox(BattleConfig.GetTroopPos(self:GetLoc()), -1, nil, nil, true, OnMoveFinished)
end

------------------------------------------------

function EntityTroop:DialogWhenSectionBye(callback)
    self.display:HeroDialog("battle_section_bye", callback)
end

function EntityTroop:MoveForwardWhenSectionBye(callback)
    local targetPos = self:GetPosSandbox()
    if BattleConstants.Side.ATT == self:GetSide() then
        targetPos.y = targetPos.y + 1100
    elseif BattleConstants.Side.DEF == self:GetSide() then
        targetPos.y = targetPos.y - 1100
    end

    local duration = self:MoveInSandbox(targetPos, -1, nil, nil, true, callback)
    DelayCallMgr.DelayCall(function()
        self.display:FadeOut(duration / 3)
    end, duration / 3 * 2)
end

------------------------------------------------

function EntityTroop:FightDecisiveBattle(hpLeft, callback)
    local hitParams = {}
    local dieParams = {
        {animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5},
        {animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1}
    }

    local function OnMoveFinished()
        if hpLeft > 0 then
            self:Hurt(self:GetData().hp - hpLeft, false, 0, nil, nil, hitParams, dieParams, nil, callback)
        else
            self:Die(self:GetData().hp, false, 0, nil, nil, dieParams, true, nil, callback)
        end
    end

    local targetPos
    if BattleConstants.Side.ATT == self:GetSide() then
        targetPos = cc.p(self:GetPosSandbox().x, -90)
    elseif BattleConstants.Side.DEF == self:GetSide() then
        targetPos = cc.p(self:GetPosSandbox().x, 90)
    end

    self:MoveInSandbox(targetPos, 0.3, nil, nil, true, OnMoveFinished)
end

------------------------------------------------

function EntityTroop:ChangeSP(deltaSP, troopKilledLoc, callback)
    if not self:GetData().isSoldierTroop and BattleConstants.TROOP_LOC_NONE ~= troopKilledLoc then
        self.killingTroopsSP = self.killingTroopsSP + deltaSP
    end

    self.troop.sp = self.troop.sp + deltaSP
    if self.troop.sp < 0 then
        self.troop.sp = 0
    end

    self:Dispatch(BattleConstants.EventType.TROOP_SP_CHANGED, self.troop.sp)

    if not self.troop.dead then
        self.ui:UpdateSP(not self.showUIAlways)
    end

    self.display:ChangeSP(deltaSP, troopKilledLoc, callback)
end

------------------------------------------------

function EntityTroop:Hurt(damage, crit, extraDamage, specialEffects, attackerPos, hitParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    BattleCls.CEntityTroopBase.Hurt(self, damage, crit, extraDamage, specialEffects, attackerPos, hitParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)

    self.ui:UpdateHurt(not self.showUIAlways)
end

function EntityTroop:ReduceDamage(damage, damageType, firstOfMulti, specialEffects, buffCmdFilter, callback)
    local absorbedByBuff = false
    for _, buff in pairs(self:GetData().buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if nil == buffCmdFilter or buffCmdFilter(buffCmd) then
                if buffCmd:AbsorbDamage(damage, damageType, firstOfMulti) then
                    if nil ~= buffCmd.player and buffCmd.player.OnDamageReduced then
                        buffCmd.player:OnDamageReduced(damage, damageType, firstOfMulti)
                    end

                    absorbedByBuff = true
                end
            end
        end
    end

    self:Dispatch(BattleConstants.EventType.TROOP_DAMAGE_REDUCED, damage, damageType, firstOfMulti)

    self.display:ReduceDamage(damage, damageType, specialEffects, absorbedByBuff, callback)
end

function EntityTroop:Die(damage, crit, extraDamage, specialEffects, attackerPos, dieParams, realDie, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    local funcs = {}
    local funcChain = FuncChainMgr.GetFuncChain()

    if true == realDie then
        self:DisposeSensor_()

        for uId, buff in pairs(self.troop.buffs) do
            table.insert(funcs, {function(callback)
                self:RemoveBuff(uId, callback)
            end})
        end
    end

    table.insert(funcs, {function(callback)
        BattleCls.CEntityTroopBase.Die(self, damage, crit, extraDamage, specialEffects, attackerPos, dieParams, realDie, onHeroActionFinishedFunc, callback)
        
        if damage > 0 then
            self.ui:UpdateHurt(true)
        end
    end})

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(onAllActionsFinishedFunc)

    if self.troop.casting then
        self:QuitUltimateSkillCasting()
    end

    self.ui:Hide()
end

function EntityTroop:Recover(recover, callback)
    BattleCls.CEntityTroopBase.Recover(self, recover, callback)

    self.ui:UpdateRecover(not self.showUIAlways)
end

function EntityTroop:Revive(recover, callback)
    BattleCls.CEntityTroopBase.Revive(self, recover, callback)

    self.ui:UpdateRecover(not self.showUIAlways)

    if self.troop.casting then
        self.ui:ShowUltimateSkillCasting()
    end
end

function EntityTroop:ChangeHPMax(hpMax, callback)
    local deltaHPMax = hpMax - self.troop.hpMax
    self.troop.hpMax = hpMax

    self:Dispatch(BattleConstants.EventType.TROOP_HP_MAX_CHANGED, deltaHPMax)

    self.ui:UpdateHPMax(not self.showUIAlways)

    if nil ~= callback then callback() end
end

function EntityTroop:ResistDamageForOther(troopEntity, firstOfMulti, buffCmdFilter, callback)
    for _, buff in pairs(self:GetData().buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if nil == buffCmdFilter or buffCmdFilter(buffCmd) then
                if buffCmd:ResistDamageForOther(firstOfMulti) then
                    if nil ~= buffCmd.player and nil ~= buffCmd.player.OnDamageResistedForOther then
                        buffCmd.player:OnDamageResistedForOther(damage, damageType, firstOfMulti)
                    end
                end
            end
        end
    end

    self:Dispatch(BattleConstants.EventType.TROOP_RESIST_DAMAGE_FOR_OTHER, firstOfMulti)

    self.display:ResistDamageForOther(troopEntity, firstOfMulti, callback)
end

------------------------------------------------

function EntityTroop:PrepareSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onInfoEventFunc, callback)
    self.display:PrepareSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onInfoEventFunc, callback)
end

function EntityTroop:ReleaseSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onReleasingFunc, onInfoEventFunc, onReleaseFinishedFunc)
    self.display:ReleaseSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onReleasingFunc, onInfoEventFunc, onReleaseFinishedFunc)
end

function EntityTroop:FinishSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onInfoEventFunc, callback)
    self.display:FinishSkill(skillInfo, skillType, friendLocs, enemyLocs, targetSelectType, onInfoEventFunc, callback)
end

------------------------------------------------

function EntityTroop:PlayHittedBySkill(hitEffects, skillType, attackerLoc, callback)
    self.display:PlayHittedBySkill(hitEffects, skillType, attackerLoc, callback)
end

------------------------------------------------

function EntityTroop:Dodge(callback)
    self.display:Dodge(callback)
end

function EntityTroop:Evade(callback)
    self.display:Evade(callback)
end

function EntityTroop:Miss(callback)
    self.display:Miss(callback)
end

------------------------------------------------

function EntityTroop:StartTurn(skillType, skillId)
    self:Dispatch(BattleConstants.EventType.TROOP_TURN_STARTED, skillType, skillId)
end

function EntityTroop:FinishTurn(skillType, skillId)
    if not self:GetData().isSoldierTroop and self.killingTroopsSP > 0 then
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.KILLING_SP)
        textNode:Show(cc.pAdd(self.display:GetPosScreen(), self.display.TEXT_DELTA_POS), self.killingTroopsSP, 1, nil)

        self.killingTroopsSP = 0
    end

    if BattleConstants.SkillType.ULTIMATE ~= skillType then
        for _, buff in pairs(self:GetData().buffs) do
            buff:AddRound()
            for _, buffCmd in pairs(buff.buffCmds) do
                if nil ~= buffCmd.player and nil ~= buffCmd.player.OnBuffRoundAdded then
                    buffCmd.player:OnBuffRoundAdded()
                end
            end
        end
    end

    self:Dispatch(BattleConstants.EventType.TROOP_TURN_FINISHED, skillType, skillId)
end

------------------------------------------------

function EntityTroop:PlayHeroShow(callback)
    BattleStage.ShowModal({self:GetLoc()})
    BattleUI.ShowHeroUI()

    local function OnShowOver()
        BattleStage.HideModal()
        self.ui:ShowName()
        if nil ~= callback then callback() end
    end

    DelayCallMgr.DelayCall(function()
        self.display:GetHero():Show()
        self.display:GetHero():HeroShow(function()
            BattleMgr.Pause()

            local closeTimer = nil

            closeTimer = wolf.TimerMgr:GetInstance():CreateTimer(function()
                closeTimer = nil
                PageMgr.CloseView()
            end, 30, true)

            PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(self.troop.champId, function()
                if closeTimer then
                     wolf.TimerMgr:GetInstance():RemoveTimer(closeTimer)
                     closeTimer = nil
                end

                BattleMgr.Resume()
                DelayCallMgr.DelayCall(OnShowOver, DelayCallMgr.NEXT_FRAME)
            end, nil, nil, true))
        end)
    end, 2.5)
end

------------------------------------------------

function EntityTroop:ChangeFormationType(formationType, moveImmediately, callback)
    if formationType ~= self.formationType then
        self.formationType = formationType

        self.display:UpdateFormation(moveImmediately, callback)
    
    else
        if nil ~= callback then callback() end
    end
end

------------------------------------------------

function EntityTroop:HeroGoToSoloPos(callback)
    self.display:AvatarOutOfFormation(self.display:GetHero(), true)
    self.display:GetHero():SetPosSandbox(BattleConfig.GetHeroSoloPos(self.troop.side))

    self.display:GetHero():Hide()

    if nil ~= callback then callback() end  
end

function EntityTroop:HeroGoToSoloedPos(callback)
    self.display:AvatarOutOfFormation(self.display:GetHero(), true)
    self.display:GetHero():PlayMove(BattleConfig.GetHeroSoloedPos(self.troop.side), 0.3, null, null, true, false, callback)
end

function EntityTroop:WatchSolo(callback)
    self:MoveInSandbox(BattleScheduler.GetTroopSoloPos(self:GetLoc()), 0.3, nil, nil, false, callback)
    self.watchingSolo = true
end

function EntityTroop:Solo(soloedTroopEntity, callback)
    local myHero = self.display:GetHero()
    local soloedHero = soloedTroopEntity.display:GetHero()

    myHero:Show()

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFunc(BattleCls.CDispHero.BeatBackAttack, myHero, soloedHero, 2)
    funcChain:PushDelay(0.1)
    funcChain:PushFunc(BattleCls.CDispHero.MultipleAttack, myHero, soloedHero, 3)
    funcChain:Run(callback)
end

--function EntityTroop:ShowSoloResult(win, callback)
--    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SOLO_RESULT)
--    textNode:Show(self.display:GetHero():GetPosScreen(nil, 100), win)

--    DelayCallMgr.DelayCall(function() if nil ~= callback then callback() end end, 0.5)
--end

function EntityTroop:SoloWin(soloedTroopEntity, callback)
    local myHero = self.display:GetHero()
    local soloedHero = soloedTroopEntity.display:GetHero()
    myHero:GatherForceAttack(soloedHero, callback)
end

function EntityTroop:SoloedWin(soloTroopEntity, callback)
    local myHero = self.display:GetHero()
    local soloHero = soloTroopEntity.display:GetHero()

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFunc(BattleCls.CDispHero.BeatBackAttack, myHero, soloHero, 1)
    funcChain:PushFunc(BattleCls.CDispHero.MultipleAttack, myHero, soloHero, 3)
    funcChain:Run(callback)
end

function EntityTroop:HeroGoBackToTroop(callback)
    self.display:AvatarInFormation(self.display:GetHero())
    
    self.display:GetHero():PlayMove(BattleConfig.GetTroopFormation(self.troop.type, BattleConstants.FormationType.NORMAL, self.troop.side)[1],
        0.3, null, null, true, false, function()
            self.display:GetHero():ResetDir()
            if nil ~= callback then callback() end
        end)
end

function EntityTroop:FinishWatchSolo(callback)
    self.watchingSolo = false
    self:MoveInSandbox(BattleConfig.GetTroopPos(self:GetLoc()), 0.3, nil, nil, false, callback)
end

------------------------------------------------

function EntityTroop:EnterUltimateSkillCasting(callback)
    if self.troop.casting then
        if nil ~= callback then callback() end
        return
    end

    self.troop.casting = true

    self:Dispatch(BattleConstants.EventType.TROOP_ENTER_ULTIMATE_SKILL_CASTING)

    self.ui:ShowUltimateSkillCasting()
    
    self.display:EnterUltimateSkillCasting(callback)
end

function EntityTroop:QuitUltimateSkillCasting(interrupted, callback)
    if not self.troop.casting then
        if nil ~= callback then callback() end
        return
    end

    self.troop.casting = false

    self:Dispatch(BattleConstants.EventType.TROOP_QUIT_ULTIMATE_SKILL_CASTING)

    self.ui:HideUltimateSkillCasting()
    
    self.display:QuitUltimateSkillCasting(interrupted, callback)
end

------------------------------------------------

function EntityTroop:SelectAsUltimateSkillTarget(select)
    self.display:SelectAsUltimateSkillTarget(select)
end

function EntityTroop:SelectedAsTarget(callback)
    self.display:SelectedAsTarget(callback)
end

------------------------------------------------

return EntityTroop