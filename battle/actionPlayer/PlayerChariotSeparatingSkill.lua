local PlayerChariotSeparatingSkill = class("PlayerChariotSeparatingSkill", BattleCls.CPlayerCommonSkill)

function PlayerChariotSeparatingSkill:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerChariotSeparatingSkill:SetSkillInfo_()
    BattleCls.CPlayerCommonSkill.SetSkillInfo_(self)

    if nil == self.skillInfo.separationAttack then
        self.skillInfo.separationAttack = {}
    end
end

function PlayerChariotSeparatingSkill:Prepare_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    if self.skillInfo.separationAttack.hideFriends then
        for _, troopEntity in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
            if troopEntity:GetSide() == self.side and troopEntity ~= self.troopEntity then
                table.insert(funcs, {function(callback) troopEntity:GetDisplay():FadeOut(0.2, callback) end})
            end
        end
    end

    table.insert(funcs, {BattleCls.CPlayerCommonSkill.Prepare_, self})

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerChariotSeparatingSkill:Skill_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    table.insert(funcs, {function(callback) self:SeparationsAttack_(callback) end})

    table.insert(funcs, {BattleCls.CPlayerCommonSkill.Skill_, self})
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerChariotSeparatingSkill:Finish_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    if self.skillInfo.separationAttack.hideFriends then
        for _, troopEntity in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
            if troopEntity:GetSide() == self.side then
                table.insert(funcs, {function(callback) troopEntity:GetDisplay():FadeIn(0.2, callback) end})
            end
        end
    else
        table.insert(funcs, {function(callback) self.troopDisplay:FadeIn(0.2, callback) end})
    end

    table.insert(funcs, {BattleCls.CPlayerCommonSkill.Finish_, self})
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerChariotSeparatingSkill:SeparationsAttack_(callback)
    local hitDelay = self.skillInfo.hitDelay
    local hitSequence = self.skillInfo.hitSequence

    local targetLocs
    self.enemyLocs = table.keys(self.actGroupsOfEnemies)
    if BattleConstants.SkillTargetType.ROW == self.act.targetSelectType then
        targetLocs = {}
        for loc = (self.targetRow - 1) * BattleConfig.COLUMN_COUNT_MINI + 1, self.targetRow * BattleConfig.COLUMN_COUNT_MINI do
            if BattleConstants.Side.ATT == self.side then
                table.insert(targetLocs, BattleConfig.ConverMiniLoc2Loc(loc + BattleConfig.DEF_OFFSET_MINI))
            else
                table.insert(targetLocs, BattleConfig.ConverMiniLoc2Loc(loc))
            end
        end
    else
        targetLocs = self.enemyLocs
    end

    self.troopDisplay:FadeOut(0.2)

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    local separation
    for _, loc in pairs(targetLocs) do
        table.insert(funcs, {function(callback)
            local delay = (nil ~= hitDelay) and BattleHelper.GetDelayForTroop(loc, hitDelay, hitSequence) or 0
            DelayCallMgr.DelayCall(function()
                separation = self.troopEntity:CreateSeparation()
                self:SetSeparationChariotBornPoint_(separation, loc)
                self:OperateSeparation_(separation, loc, callback)
            end, delay)
        end})
    end 

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerChariotSeparatingSkill:SetSeparationChariotBornPoint_(separation, loc)
    local sperationConfig = self.skillInfo.separationAttack
    local chariot = separation:GetHero()

    if nil ~= sperationConfig.bornPoint then
        chariot:SetPosSandbox(BattleHelper.GetPosByConfig(sperationConfig.bornPoint, self.side, loc))
    end

    if chariot:GetPosSandbox().y < BattleConfig.GetTroopPos(loc).y then
        chariot:SetDir(1, true)
    else
        chariot:SetDir(5, true)
    end
    chariot:SetAlpha(0)
end

function PlayerChariotSeparatingSkill:OperateSeparation_(separation, loc, callback)
    local sperationConfig = self.skillInfo.separationAttack
    local chariot = separation:GetHero()

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        chariot:FadeIn(0.2, callback)
    end)

    local skillConfigRunOver = false
    local fadedOut = false

    funcChain:PushFunc(function(callback)
        DelayCallMgr.DelayCall(function()
            if nil ~= onStartAttackingFunc then onStartAttackingFunc() end
            chariot:PlayCloseAttack(function()
                if false ~= table.indexof(self.enemyLocs, loc) then
                    self:PlayHittedEffectsForTroop_(loc)
                    DelayCallMgr.DelayCall(function()
                        self:RunChildActsOfTroop_(loc)
                    end, self.skillInfo.hitActDelaySinceEffect or 0)
                end
            end, callback)
        end, sperationConfig.attackActionDelay or 0)

        separation:RunSkillConfig_(sperationConfig, {}, {loc}, loc,
            function(eventName, params, callback)
                if nil == params then params = {} end
                params.separation = separation
                params.separationLoc = loc
                self:OnInfoEvent_(eventName, params, callback)
            end,
            function()
                skillConfigRunOver = true
                if fadedOut then
                     self.troopEntity:DisposeSeparation(separation)
                end
            end)
    end)

    if nil ~= sperationConfig.disappearDelay then
        funcChain:PushDelay(sperationConfig.disappearDelay)
    end

    funcChain:PushFunc(function(callback)
        chariot:FadeOut(0.2, function()
            fadedOut = true
            if skillConfigRunOver then
                 self.troopEntity:DisposeSeparation(separation)
            end

            if nil ~= callback then callback() end
        end)
    end)

    funcChain:Run(callback)
end

return PlayerChariotSeparatingSkill