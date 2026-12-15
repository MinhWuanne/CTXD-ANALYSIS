-- 技能播放的抽象类，实现基本的控制子节点播放接口
local PlayerAbstractSkill = class("PlayerAbstractSkill", BattleCls.CPlayerBase)

function PlayerAbstractSkill:Run(act)
    assert(
        iskindof(act, "ActSkill") or
        iskindof(act, "ActHitBack") or
        iskindof(act, "ActEightDiagrams")
    )
    
    BattleHelper.Trace("Player Skill: skillType=" .. act.skillType)

    self.act = act

    self:HandleAct_()

    self.troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    self.troopDisplay = self.troopEntity:GetDisplay()
    self.hero = self.troopDisplay:GetHero()

    self.side = BattleConfig.GetSide(self.act.srcTroop)

    self:ClassifyChildActsByTroop_()

    self:SetSkillInfo_()

    if BattleConstants.SkillTargetType.SINGLE == self.act.targetSelectType then
        self.targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop)
        if nil ~= self.targetTroopEntity then
            self.targetTroopDisplay = self.targetTroopEntity:GetDisplay()
            self.targetHero = self.targetTroopDisplay:GetHero()
        end
    
    elseif BattleConstants.SkillTargetType.ROW == self.act.targetSelectType then
        local rows = {}
        local row
        for _, actGroup in pairs(self.actGroupsOfHit) do
            row = BattleConfig.GetRow(actGroup.actBatches[1].srcTroop)
            if false == table.indexof(rows, row) then
                table.insert(rows, row)
            end
        end
        if 1 == #rows then
            self.targetRow = rows[1]
        end
    end

    self.actGroupsPlayInterval = self.skillInfo.debuffEnemiesAfterHit or 0.1

    if true == self.skillInfo.controlMultiHitByPlayer then
        self.hitPlayers = {}

--        self.skillInfo.hitDelay = nil
--        self.skillInfo.hitSequence = nil
--        self.skillInfo.hitEffects = nil
--        self.skillInfo.hitActDelaySinceEffect = nil
    end

    if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
        BattleConstants.SkillType.ORDINARY == self.act.skillType or
        BattleConstants.SkillType.ATTACK == self.act.skillType or
        BattleConstants.SkillType.EIGHT_DIAGRAMS == self.act.skillType
    then
        BattleScheduler.battle.sidesInfo[self.side].preAttacker = self.act.srcTroop
    end

    self:InitStepConditions_()

    local function DoRunSkill()
        self.troopEntity:SetSkilling(true, self.act.skillType)

        if  BattleConstants.SkillType.ATTACK == self.act.skillType or
            BattleConstants.SkillType.ULTIMATE == self.act.skillType or
            BattleConstants.SkillType.ORDINARY == self.act.skillType or
            BattleConstants.SkillType.EIGHT_DIAGRAMS == self.act.skillType
        then
            self.troopEntity:StartTurn(self.act.skillType, self.act.skillId)
        end

        BattleCls.CPlayerBase.Run(self, act)
    end

    if  BattleConstants.ActType.HIT_BACK == self.act.type or
        BattleConstants.SkillType.TRIGGER == self.act.skillType or
        BattleConstants.SkillType.EIGHT_DIAGRAMS == self.act.skillType
    then
        DoRunSkill()

    else
        local function WaitMeCloseAttackBack(callback)
            local function OnCloseAttGoBackArrived()
                self.troopEntity:RemoveEventListener(BattleConstants.EventType.CLOSE_ATT_GO_BACK_ARRIVED, OnCloseAttGoBackArrived)
                
                if nil ~= callback then callback() end
            end

            if iskindof(self.troopEntity, "EntityCloseTroop") and self.troopEntity.goingBackAfterAttack then
                self.troopEntity:AddEventListener(BattleConstants.EventType.CLOSE_ATT_GO_BACK_ARRIVED, OnCloseAttGoBackArrived)
            else
                if nil ~= callback then callback() end
            end
        end

        local function WaitTargetCloseAttackBack(callback)
            local function OnCloseAttGoBackArrived()
                self.targetTroopEntity:RemoveEventListener(BattleConstants.EventType.CLOSE_ATT_GO_BACK_ARRIVED, OnCloseAttGoBackArrived)
                if nil ~= callback then callback() end
            end

            if nil ~= self.targetTroopEntity and iskindof(self.targetTroopEntity, "EntityCloseTroop") and self.targetTroopEntity.goingBackAfterAttack then
                self.targetTroopEntity:AddEventListener(BattleConstants.EventType.CLOSE_ATT_GO_BACK_ARRIVED, OnCloseAttGoBackArrived)
            else
                if nil ~= callback then callback() end
            end
        end

        local function WaitMeAllAvatarsIdle(callback)
            local function OnAllAvatarsIdle()
                self.troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_ALL_AVATARS_IDLE, OnAllAvatarsIdle)
                if nil ~= callback then callback() end
            end

            if not self.troopDisplay.allAvatarsIdle then
                self.troopEntity:AddEventListener(BattleConstants.EventType.TROOP_ALL_AVATARS_IDLE, OnAllAvatarsIdle)
            else
                if nil ~= callback then callback() end
            end
        end

        local funcChain = FuncChainMgr.GetFuncChain()
        funcChain:PushFuncsCallbackLast({WaitMeCloseAttackBack}, {WaitTargetCloseAttackBack}, {WaitMeAllAvatarsIdle})
        funcChain:Run(DoRunSkill)
    end
end

function PlayerAbstractSkill:SetSkillInfo_()
    self.skillInfo = BattleHelper.GetSkillInfo(self.act.skillType, self.act.skillId, self.troopEntity:GetData().type)
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId
end

function PlayerAbstractSkill:FinishAct_()
    self.troopEntity:SetSkilling(false)

    if  BattleConstants.SkillType.ATTACK == self.act.skillType or
        BattleConstants.SkillType.ULTIMATE == self.act.skillType or
        BattleConstants.SkillType.ORDINARY == self.act.skillType or
        BattleConstants.SkillType.EIGHT_DIAGRAMS == self.act.skillType
    then
        self.troopEntity:FinishTurn(self.act.skillType, self.act.skillId)
    end

    local function IsKillerSP(act)
        return BattleConstants.ActType.SP == act.type
        and nil ~= act.parentAct.type
        and BattleConstants.ActType.DIE == act.parentAct.type
        and not act.started
    end

    local acts = self.act:SearchActChildren(IsKillerSP)
    if #acts > 0 then
        self:PlayChildActs_(acts, function()
            BattleCls.CPlayerBase.FinishAct_(self)
        end)
    else
        BattleCls.CPlayerBase.FinishAct_(self)
    end
end

function PlayerAbstractSkill:HandleAct_()

end

function PlayerAbstractSkill:OnActRun_(act, player)
    BattleCls.CPlayerBase.OnActRun_(self, act, player)

    if true == self.skillInfo.controlMultiHitByPlayer then
        if  (BattleConstants.ActType.HURT == act.type or
            BattleConstants.ActType.DODGE == act.type or
            BattleConstants.ActType.EVADE == act.type or
            BattleConstants.ActType.MISS == act.type) and
            BattleConfig.GetSide(act.srcTroop) ~= self.side
        then
            if nil == self.hitPlayers[act.srcTroop] then
                self.hitPlayers[act.srcTroop] = {}
            end
            table.insert(self.hitPlayers[act.srcTroop], player)
        end
    end
end

-------------------------------------------------------------

function PlayerAbstractSkill:GetActSP_()
    for _, act in pairs(self.act.childActs) do
        if BattleConstants.ActType.SP == act.type and
            act.srcTroop == self.act.srcTroop
        then
            self.actSp = act
            break
        end
    end
end

function PlayerAbstractSkill:GetActUltimateSkillEnd_()
    for _, act in pairs(self.act.childActs) do
        if BattleConstants.ActType.ULITMATE_SKILL_END == act.type and
            act.srcTroop == self.act.srcTroop
        then
            self.actUltimateSkillEnd = act
            break
        end
    end
end

function PlayerAbstractSkill:GetActsHurtMyself_()
    self.actsHurtMyself = {}
    for _, act in pairs(self.act.childActs) do
        if  BattleConstants.ActType.HURT == act.type and
            act.srcTroop == self.act.srcTroop
        then
            table.insert(self.actsHurtMyself, act)
        end
    end
end

function PlayerAbstractSkill:GetActsTriggerSkill_()
    self.actsTriggerSkill = {}
    for _, act in pairs(self.act.childActs) do
        if  BattleConstants.ActType.SKILL == act.type and
            BattleConstants.SkillType.TRIGGER == act.skillType and
            act.srcTroop == self.act.srcTroop
        then
            table.insert(self.actsTriggerSkill, act)
        end
    end
end

function PlayerAbstractSkill:ClassifyChildActsByTroop_()
    self:GetActSP_()
    self:GetActUltimateSkillEnd_()
    self:GetActsHurtMyself_()
    self:GetActsTriggerSkill_()
    
    self.actGroupsOfFriends = {}
    self.actGroupsOfEnemies = {} 

    self.actGroupsOfHit = {}

    local lastHit = nil

    local mySide = self.side
    for _, act in pairs(self.act.childActs) do
        if  act ~= self.actSp and
            act ~= self.actUltimateSkillEnd and
            false == table.indexof(self.actsHurtMyself, act) and
            false == table.indexof(self.actsTriggerSkill, act)
        then
            if BattleConfig.GetSide(act.srcTroop) == mySide then
                if nil == self.actGroupsOfFriends[act.srcTroop] then
                    self.actGroupsOfFriends[act.srcTroop] = {acts = {}, played = false}
                end
                table.insert(self.actGroupsOfFriends[act.srcTroop].acts, act)
            
            else
                if nil == self.actGroupsOfEnemies[act.srcTroop] then
                    self.actGroupsOfEnemies[act.srcTroop] = {acts = {}, played = false}
                end
                table.insert(self.actGroupsOfEnemies[act.srcTroop].acts, act)
            end
        end
    end

    local function IsBatchNode(act)
        return
            BattleConstants.ActType.HURT == act.type or
            BattleConstants.ActType.MISS == act.type or
            BattleConstants.ActType.DODGE == act.type or
            BattleConstants.ActType.EVADE == act.type
    end

    for _, actGroups in pairs({self.actGroupsOfFriends, self.actGroupsOfEnemies}) do
        for loc, actGroup in pairs(actGroups) do
            actGroup.actBatches = {}
            local lastBatchNode = nil
            for _, act in pairs(actGroup.acts) do
                if IsBatchNode(act) then
                    table.insert(actGroup.actBatches, act)
                    lastBatchNode = act
                else
                    if nil == lastBatchNode then
                        table.insert(actGroup.actBatches, act)
                    else
                        lastBatchNode:AddRelatedAct(act)
                    end
                end
            end
        end
    end

    local actGroup
    for loc, actGroup in pairs(self.actGroupsOfEnemies) do
        for _, act in pairs(actGroup.actBatches) do
            if IsBatchNode(act) then
                actGroup = {acts = {act}, actBatches = {act}, played = false}
                table.insert(self.actGroupsOfHit, actGroup)
                for _, relatedAct in pairs(act.relatedActs) do
                    table.insert(actGroup, relatedAct)
                end
            end
        end
    end
end

-------------------------------------------------------------

function PlayerAbstractSkill:ChangeSp_(callback)
    local function OnChangeSpFinished()
        if nil ~= callback then callback() end
    end

    if nil ~= self.actSp then
        assert(not self.actSp.started)
        self.actSp:AddEventListener(BattleConstants.EventType.ACT_FINISHED, OnChangeSpFinished)
        self:PlayChildAct_(self.actSp)
    else
        OnChangeSpFinished()
    end
end

function PlayerAbstractSkill:QuitUltimateSkillCasting_(callback)
    local function OnQuitUltimateSkillCastingFinished()
        if nil ~= callback then callback() end
    end
    
    if nil ~= self.actUltimateSkillEnd then
        assert(not self.actUltimateSkillEnd.started)
        self.actUltimateSkillEnd:AddEventListener(BattleConstants.EventType.ACT_FINISHED, OnQuitUltimateSkillCastingFinished)
        self:PlayChildAct_(self.actUltimateSkillEnd)
    else
        OnQuitUltimateSkillCastingFinished()
    end
end

function PlayerAbstractSkill:HurtMyself_(callback)
    if #self.actsHurtMyself > 0 then
        local funcChain = FuncChainMgr.GetFuncChain()
        for _, act in pairs(self.actsHurtMyself) do
            assert(not act.started)
            funcChain:PushFunc(BattleCls.CPlayerBase.PlayChildActs_, self, {act})
        end
        funcChain:Run(callback)

    else
        if nil ~= callback then callback() end
    end
end

function PlayerAbstractSkill:TriggerSkill_(callback)
    if #self.actsTriggerSkill > 0 then
        local funcChain = FuncChainMgr.GetFuncChain()
        for _, act in pairs(self.actsTriggerSkill) do
            assert(not act.started)
            funcChain:PushFunc(BattleCls.CPlayerBase.PlayChildActs_, self, {act})
        end
        funcChain:Run(callback)
    
    else
        if nil ~= callback then callback() end
    end
end

-------------------------------------------------------------

function PlayerAbstractSkill:RunChildActsOfSideSync_(side, allActsStartedCallback)
    local actGroups
    if side == self.side then
        actGroups = self.actGroupsOfFriends
    else
        actGroups = self.actGroupsOfEnemies
    end
    
    local actGroupsNum = 0
    local actGroupsOfAllActsStartedNum = 0

    local function OnAllActsOfOneActGroupStarted()
        actGroupsOfAllActsStartedNum = actGroupsOfAllActsStartedNum + 1
        if actGroupsOfAllActsStartedNum == actGroupsNum then
            if nil ~= allActsStartedCallback then allActsStartedCallback() end
        end
    end

    for loc, actGroup in pairs(actGroups) do
        if not actGroup.played then
            actGroupsNum = actGroupsNum + 1
        end
    end

    if 0 == actGroupsNum then
        if nil ~= allActsStartedCallback then allActsStartedCallback() end
    else
        for loc, actGroup in pairs(actGroups) do
            if not actGroup.played then
                self:PlayActGroupOfOneTroop_(actGroup, OnAllActsOfOneActGroupStarted)
            end
        end
    end
end

function PlayerAbstractSkill:RunChildActsOfTroop_(loc, allActsStartedCallback)
    local actGroups
    if self.side == BattleConfig.GetSide(loc) then
        actGroups = self.actGroupsOfFriends
    else
        actGroups = self.actGroupsOfEnemies
    end

    if nil ~= actGroups[loc] and false == actGroups[loc].played then
        self:PlayActGroupOfOneTroop_(actGroups[loc], allActsStartedCallback)
    else
        if nil ~= allActsStartedCallback then allActsStartedCallback() end
    end
end

-------------------------------------------------------------

-- usually called when shill has some hit actions with same target 
function PlayerAbstractSkill:RunNextHitActGroup_(allActsStartedCallback)
    local actGroupToRun
    for _, actGroup in pairs(self.actGroupsOfHit) do
        if false == actGroup.played then
            actGroupToRun = actGroup
            break
        end
    end

    if nil ~= actGroupToRun then
        self:PlayHittedEffectsForTroop_(actGroupToRun.acts[1].srcTroop)

        DelayCallMgr.DelayCall(function()
            self:PlayActGroupOfOneTroop_(actGroupToRun, allActsStartedCallback)
        end, self.skillInfo.hitActDelaySinceEffect or 0)
        return actGroupToRun.acts[1].srcTroop, actGroupToRun
    
    else
        if nil ~= allActsStartedCallback then allActsStartedCallback() end
        return BattleConstants.TROOP_LOC_NONE
    end
end

-------------------------------------------------------------

function PlayerAbstractSkill:PlayActGroupOfOneTroop_(actGroup, allActsStartedCallback)
    if actGroup.played then return end

    for i, act in pairs(actGroup.actBatches) do
        DelayCallMgr.DelayCall(function()
            self:PlayChildAct_(act)
            if i == #actGroup.actBatches then
                if nil ~= allActsStartedCallback then allActsStartedCallback() end
            end
        end, (i - 1) * self.actGroupsPlayInterval)
    end

    actGroup.played = true
end

-------------------------------------------------------------
--获取打击延迟时间，并将打击动画加入到一个方法chain中，按照对应的延迟进行分批调用PlayHittedEffectsForTroop_
function PlayerAbstractSkill:RunHitEnemiesBySkillInfo_(allActsStartedCallback)
    local hitDelay = self.skillInfo.hitDelay
    local hitSequence = self.skillInfo.hitSequence

    local hitActDelaySinceEffect = self.skillInfo.hitActDelaySinceEffect or 0

    if nil == hitDelay then
        for loc, _ in pairs(self.actGroupsOfEnemies) do
            self:PlayHittedEffectsForTroop_(loc)
        end
        
        DelayCallMgr.DelayCall(function()
            self:RunChildActsOfSideSync_(1 - self.side, allActsStartedCallback)
        end, hitActDelaySinceEffect)
    
    else
        local funcChain = FuncChainMgr.GetFuncChain()
        local funcs = {}

        for loc, _ in pairs(self.actGroupsOfEnemies) do
            table.insert(funcs, {function(callback)
                local delay = BattleHelper.GetDelayForTroop(loc, hitDelay, hitSequence)

                DelayCallMgr.DelayCall(function() self:PlayHittedEffectsForTroop_(loc) end, delay)
                DelayCallMgr.DelayCall(function() self:RunChildActsOfTroop_(loc, callback) end, delay + hitActDelaySinceEffect)
            end})
        end 

        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(allActsStartedCallback)
    end
end

--播放友军buff?
function PlayerAbstractSkill:RunBuffFriendsBySkillInfo_(allActsStartedCallback)
    local buffFriendActDelay
    local buffFriendActSequence
    --废弃了?(是否按照友方部队动画的delay和seq运行友方部队的actions)
    if true == self.skillInfo.buffFriendActRunWithEffect then
        buffFriendActDelay = self.skillInfo.releaseEffectsOnFriendDelay
        buffFriendActSequence = self.skillInfo.releaseEffectsOnFriendSequence
    else
        buffFriendActDelay = self.skillInfo.buffFriendActDelay
        buffFriendActSequence = self.skillInfo.buffFriendActSequence
    end

    if nil == buffFriendActDelay then
        self:RunChildActsOfSideSync_(self.side, allActsStartedCallback)
    
    else
        local funcChain = FuncChainMgr.GetFuncChain()
        local funcs = {}

        for loc, _ in pairs(self.actGroupsOfFriends) do
            table.insert(funcs, {function(callback)
                local delay = BattleHelper.GetDelayForTroop(loc, buffFriendActDelay, buffFriendActSequence)
                DelayCallMgr.DelayCall(function() self:RunChildActsOfTroop_(loc, callback) end, delay)
            end})  
        end
    
        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(allActsStartedCallback)
    end
end

-------------------------------------------------------------
--播放打击的动画
function PlayerAbstractSkill:PlayHittedEffectsForTroop_(loc)
    local enemyEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
    enemyEntity:PlayHittedBySkill(self.skillInfo.hitEffects, self.act.skillType, self.act.srcTroop)
end

-------------------------------------------------------------

function PlayerAbstractSkill:WaitSkillMinDuration_(callback)  
    DelayCallMgr.DelayCall(function()
        if nil ~= callback then callback() end
    end, self.skillInfo.minDuration or 0)
end

-------------------------------------------------------------

function PlayerAbstractSkill:Update(delta)
    if nil ~= next(self.stepFuncs) then
        local funcsToRun = {}
        local allConditionsFit
        for func, conditions in pairs(self.stepFuncs) do
            allConditionsFit = true
            for _, condition in pairs(conditions) do
                if not self.stepConditions[condition] then
                    allConditionsFit = false
                    break
                end
            end
            if allConditionsFit then
                table.insert(funcsToRun, func)
            end
        end

        for _, func in pairs(funcsToRun) do
            self.stepFuncs[func] = nil
            func()
        end
    end

    BattleCls.CPlayerBase.Update(self, delta)
end

-------------------------------------------------------------

function PlayerAbstractSkill:InitStepConditions_()
    self.stepConditions = {}
    self.stepFuncs = {}
end

function PlayerAbstractSkill:CheckAndRunFuncByConditions_(func, conditions)
    local allConditionsFit = true
    for _, condition in pairs(conditions) do
        if not self.stepConditions[condition] then
            allConditionsFit = false
            break
        end
    end

    if allConditionsFit then
        func()
    else
        self.stepFuncs[func] = conditions
    end
end

return PlayerAbstractSkill