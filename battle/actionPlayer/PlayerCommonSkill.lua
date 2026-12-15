-- 技能播放类，实现根据配置表播放技能
local PlayerCommonSkill = class("PlayerCommonSkill", BattleCls.CPlayerAbstractSkill)

function PlayerCommonSkill:Run(act)
    if  (BattleConstants.SkillType.ORDINARY == act.skillType and true ~= BattleHelper.GetSkillInfo(act.skillType, act.skillId, nil).useSkillAction) or
        (BattleConstants.SkillType.TRIGGER == act.skillType and true ~= BattleHelper.GetSkillInfo(act.skillType, act.skillId, nil).useSkillAction)
    then
        self.autoRunHitEnemiesBySkillInfo = false
        self.autoRunBuffFriendsBySkillInfo = false
    else
        self.autoRunHitEnemiesBySkillInfo = true
        self.autoRunBuffFriendsBySkillInfo = true
    end

    BattleCls.CPlayerAbstractSkill.Run(self, act)
end

function PlayerCommonSkill:DoRun_()
    self:ControlRoundWithAct_()

    self:GenFriendLocs_()
    self:GenEnemyLocs_()

    local funcChain = FuncChainMgr.GetFuncChain()

    --设置受伤害UI的位置
    if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
        BattleConstants.SkillType.CHARIOT == self.act.skillType
    then
        BattleUI.SetTotalDamageSide(1 - self.side)
    end

    --选择目标和展示技能模型步骤
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            if self.act.selectMinHPAsTarget then
                assert(nil ~= self.targetTroopEntity, self.act.skillId)
                self.targetTroopEntity:SelectedAsTarget(callback)
            else
                if nil ~= callback then callback() end
            end
        end},
        {function(callback)
            if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
                BattleConstants.SkillType.CHARIOT == self.act.skillType
            then
                self:ShowModal_(callback)
            else
                if nil ~= callback then callback() end
            end
        end})

    --预加载技能和技能播放步骤
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
                (BattleConstants.SkillType.ORDINARY == self.act.skillType and self.skillInfo.useSkillAction) or
                (BattleConstants.SkillType.TRIGGER == self.act.skillType and self.skillInfo.useSkillAction) or
                BattleConstants.SkillType.CHARIOT == self.act.skillType or
                BattleConstants.SkillType.EIGHT_DIAGRAMS == self.act.skillType
            then
                local funcChain = FuncChainMgr.GetFuncChain()
                funcChain:PushFuncsCallbackLast(
                    {function(callback) self.troopEntity:PreLoadSkillRes(callback) end},
                    {function(callback) self.troopEntity:PreLoadSkillAction(self.act.skillType, self.act.skillId, callback) end})
                funcChain:Run(callback)
            else
                if nil ~= callback then callback() end
            end
        end},
        {function(callback)
            if  BattleConstants.SkillType.ULTIMATE == self.act.skillType and
                not self.troopEntity:GetData().isNPCHero
            then
                BattleUI.PlaySkill(self.act, callback)
            else
                if nil ~= callback then callback() end
            end
        end})

    --摄像机聚焦，改变怒气和改变技能释放状态为完毕状态步骤(应该是和上面播放技能差不多同时进行)
    funcChain:PushFuncsCallbackFixed(
        {BattleHelper.RunOperationsByConfig, self.troopDisplay, self.skillInfo.operations},
        {function(callback) self:Prepare_(callback) end}
    )

    --播放技能打击效果,和武将模型施放技能的动画(是武将模型动画，不是技能动画),播放敌人和自身BUFF步骤
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            if self.autoRunHitEnemiesBySkillInfo then
                self:RunHitEnemiesBySkillInfo_(callback)
            else
                if nil ~= callback then callback() end
            end
        end},
        {function(callback)
            if self.autoRunBuffFriendsBySkillInfo then
                self:RunBuffFriendsBySkillInfo_()
            end
            if nil ~= callback then callback() end
        end},
        {function(callback)
            self:Skill_(callback)
        end})

    --播放战斗
    --隐藏技能模型和技能总伤害步骤
    funcChain:PushFunc(function(callback)
        self:CheckAndRunFuncByConditions_(function()
            self:Finish_(function()
                self:RunLeftChildActs_(BattleConstants.PlayActSequence.SYNC)
                self:WaitAllChildActFinishedAndFinishSelf_(function()
                    if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
                        BattleConstants.SkillType.CHARIOT == self.act.skillType
                    then
                        BattleStage.HideModal()
                    end
                    if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
                        BattleConstants.SkillType.CHARIOT == self.act.skillType
                    then
                        BattleUI.ResetTotalDamage()
                    end
                end)
            end)
        end, table.keys(self.stepConditions))
    end)

    --方法链开始顺序执行
    funcChain:Run()
end

--获得所有友军的站位
function PlayerCommonSkill:GenFriendLocs_()
    self.friendLocs = {}
    for loc, _ in pairs(self.actGroupsOfFriends) do
        if false == table.indexof(self.friendLocs, loc) then
            table.insert(self.friendLocs, loc)
        end
    end
    return self.friendLocs
end

--获得所有敌军的站位
function PlayerCommonSkill:GenEnemyLocs_()
    self.enemyLocs = {}
    for loc, _ in pairs(self.actGroupsOfEnemies) do
        if false == table.indexof(self.enemyLocs, loc) then
            table.insert(self.enemyLocs, loc)
        end
    end
    return self.enemyLocs
end

-------------------------------------------------------------

-- 施法准备
function PlayerCommonSkill:Prepare_(callback)
    if BattleConstants.SkillType.ULTIMATE == self.act.skillType and BattleConstants.SkillCameraMoveType.DISABLE ~= self.skillInfo.autoCamera then
        if nil == self.skillInfo.autoCamera or BattleConstants.SkillCameraMoveType.SIDE == self.skillInfo.autoCamera then
            if BattleConstants.Side.ATT == self.side then
                BattleStage.FocusCamera(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, 0, BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
            elseif BattleConstants.Side.DEF == self.side then
                BattleStage.FocusCamera(cc.p(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.x, -BattleConfig.Camera.SKILL_FOCUS_SIDE_POS.y), 0,
                                        SKILL_FOCUS_SIDE_SCALE, 0.1, nil, false)
            end

        elseif BattleConstants.SkillCameraMoveType.CENTER == self.skillInfo.autoCamera then
            BattleStage.FocusCamera(BattleConfig.Camera.SKILL_FOCUS_CENTER_POS, 0, BattleConfig.Camera.SKILL_FOCUS_CENTER_SCALE, 0.1, nil, false)
        end
    end

    if nil ~= self.skillInfo.prepare and nil ~= self.skillInfo.prepare.camera then
        self:RunCamera_(self.skillInfo.prepare.camera)
    end

    self:QuitUltimateSkillCasting_()
    self:ChangeSp_()

    if BattleConstants.SkillReleaseType.MOVE == self.skillInfo.releaseType then
        self.troopDisplay:AvatarOutOfFormation(self.hero, true)
    end

    self.troopEntity:PrepareSkill(self.skillInfo, self.act.skillType, self.friendLocs, self.enemyLocs, self.act.targetSelectType,
        function(eventName, params, callback) self:OnInfoEvent_(eventName, params, callback) end, callback)
end

-------------------------------------------------------------

-- 施法过程(武将模型施放技能的动画(是武将模型动画，不是技能动画))
function PlayerCommonSkill:Skill_(callback)
    if nil ~= self.skillInfo.release and nil ~= self.skillInfo.release.camera then
        self:RunCamera_(self.skillInfo.release.camera)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {BattleCls.CEntityTroop.ReleaseSkill, self.troopEntity, self.skillInfo, self.act.skillType, self.friendLocs, self.enemyLocs, self.act.targetSelectType,
            function(event) self:OnSkillReleasing_(event) end, function(eventName, params, callback) self:OnInfoEvent_(eventName, params, callback) end},
        {BattleCls.CPlayerAbstractSkill.WaitSkillMinDuration_, self}
    )

    funcChain:Run(function()
        if  BattleConstants.SkillType.ULTIMATE == self.act.skillType or
            (BattleConstants.SkillType.ORDINARY == self.act.skillType and self.skillInfo.useSkillAction) or
            (BattleConstants.SkillType.TRIGGER == self.act.skillType and self.skillInfo.useSkillAction) or
            BattleConstants.SkillType.CHARIOT == self.act.skillType or
            BattleConstants.SkillType.EIGHT_DIAGRAMS == self.act.skillType
        then
            self.troopEntity:FreeSkillAction(self.act.skillType, self.act.skillId)
        end

        if nil ~= callback then callback() end
    end)
end

-------------------------------------------------------------

-- 施法完毕后返回部队
function PlayerCommonSkill:Finish_(callback)
    if nil ~= self.skillInfo.finish and nil ~= self.skillInfo.finish.camera then
        self:RunCamera_(self.skillInfo.finish.camera)
    end

    if BattleConstants.SkillType.ULTIMATE == self.act.skillType and BattleConstants.SkillCameraMoveType.DISABLE ~= self.skillInfo.autoCamera then
        BattleStage.UnFocusCamera(0.1)
    end

    local function DoFinish()
        self.troopEntity:FinishSkill(self.skillInfo, self.act.skillType, self.friendLocs, self.enemyLocs, self.act.targetSelectType,
            function(eventName, params, callback) self:OnInfoEvent_(eventName, params, callback) end, function()
                if BattleConstants.SkillReleaseType.MOVE == self.skillInfo.releaseType then
                    self.troopDisplay:AvatarInFormation(self.hero)
                end
                if nil ~= callback then callback() end
            end)
    end

    local stolenActs = self.act:SearchActTree(function(act)
        return BattleConstants.ActType.STOLEN == act.type and false == act.finished
    end)

    if #stolenActs <= 0 then
        DoFinish()
    
    else
        local actFinishedNum = 0
        local function OnStealFinished(act)
            actFinishedNum = actFinishedNum + 1
            if actFinishedNum == #stolenActs then
                DoFinish()
            end
        end

        for _, act in pairs(stolenActs) do
            act:AddEventListener(BattleConstants.EventType.ACT_FINISHED, OnStealFinished)
        end
    end
end

function PlayerCommonSkill:OnSkillReleasing_(event)
    if BattleConstants.SkillType.ORDINARY == self.act.skillType and not self.skillInfo.useSkillAction then
        --一下两个好像没什么用处?和方法链逻辑重复了?
        self:RunHitEnemiesBySkillInfo_()
        self:RunBuffFriendsBySkillInfo_()
    end
end

function PlayerCommonSkill:OnInfoEvent_(eventName, params, callback)
    if "hitted" == string.sub(eventName, 1, 6) then
        self:RunSpecificHitForHitPlayersOfRunning_(eventName, callback)
    end
end

function PlayerCommonSkill:PlayHittedEffectsForTroop_(loc, hitEffects) -- override
    local enemyEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
    enemyEntity:PlayHittedBySkill(hitEffects or self.skillInfo.hitEffects, self.act.skillType, self.act.srcTroop, function(eventName, params, callback)
        self:OnInfoEvent_(eventName, params, callback)
    end)
end

function PlayerCommonSkill:RunSpecificHitForHitPlayersOfRunning_(hittedName, callback)
    assert(true == self.skillInfo.controlMultiHitByPlayer)

    local hittedInfo = self.skillInfo[hittedName]
    assert(nil ~= hittedInfo, hittedName)

    local hitDelay = hittedInfo.hitDelay or self.skillInfo.hitDelay or {0}
    local hitSequence = hittedInfo.hitSequence or self.skillInfo.hitSequence or BattleConstants.TroopSequence.SYNC

    local hitActDelaySinceEffect = hittedInfo.hitActDelaySinceEffect or self.skillInfo.hitActDelaySinceEffect or 0
    local hitEffects = hittedInfo.hitEffects or self.skillInfo.hitEffects

    local hittedParams = hittedInfo.hittedParams or self.skillInfo.hittedParams
    local dieParams = hittedInfo.dieParams or self.skillInfo.dieParams

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for loc, players in pairs(self.hitPlayers) do
        table.insert(funcs, {function(callback)
            assert(1 == #players)
            DelayCallMgr.DelayCall(function()
                local attackerPos = hittedInfo.attackerPos or self.skillInfo.attackerPos
                if nil ~= attackerPos then
                    attackerPos = BattleHelper.GetPosByConfig(attackerPos, self.side, loc)
                end
                self:PlayHittedEffectsForTroop_(loc, hitEffects)
                DelayCallMgr.DelayCall(function()
                    players[1]:HitOnce(callback, attackerPos, hittedParams, dieParams)
                end, hitActDelaySinceEffect)
            end, BattleHelper.GetDelayForTroop(loc, hitDelay, hitSequence))
        end})
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerCommonSkill:RunCamera_(config)
    local function RunOnce(op)
        if "focus" == op.type then
            local targetPos
            if "string" == type(op.to) then
                if "hero" == op.to then
                    targetPos = self.hero:GetWorldPosSandbox()
                elseif "troop" == op.to then
                    targetPos = self.troopEntity:GetWorldPosSandbox()
                elseif "enemy" == op.to then
                    targetPos = BattleHelper.CalcEnemyTargetPos(self.act.targetSelectType, self.enemyLocs)
                end
            else
                targetPos = BattleHelper.GetPosByConfig(op.to, self.side, BattleHelper.CalcEnemyTargetPos(self.act.targetSelectType, self.enemyLocs))
            end

            local screenOffsetRatio
            if nil == op.screenOffsetRatio then
                screenOffsetRatio = cc.p(0, 0)
            elseif BattleConstants.Side.DEF == self.side then
                screenOffsetRatio = cc.p(-op.screenOffsetRatio.x, op.screenOffsetRatio.y)
            else
                screenOffsetRatio = op.screenOffsetRatio
            end
            BattleStage.FocusCamera(targetPos, op.height, op.scale, op.duration or 0.2, screenOffsetRatio, op.hideTerrain or false)
        
        elseif "unfocus" == op.type then
            BattleStage.UnFocusCamera(op.duration or 0.2)
        end
    end

    for _, op in pairs(config) do
        if nil == config.side or self.side == config.side then
            DelayCallMgr.DelayCall(RunOnce, op.delay or 0, op)
        end
    end
end

function PlayerCommonSkill:ShowModal_(callback)
    local troopsLocUpModal = table.mergeArray(table.mergeArray(table.copy(self.friendLocs), self.enemyLocs), {self.act.srcTroop})
    BattleStage.ShowModal(troopsLocUpModal, callback)
end

return PlayerCommonSkill