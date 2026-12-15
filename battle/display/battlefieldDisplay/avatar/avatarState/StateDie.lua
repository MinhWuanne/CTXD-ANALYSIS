local StateDie = class("StateDie", BattleCls.CAvatarStateBase)

local _p = cc.p
local _pAdd = cc.pAdd
local _pSub = cc.pSub
local _pMul = cc.pMul
local _pGetLength = cc.pGetLength
local _mathRandom = math.random
local _mathSin = math.sin
local _mathCos = math.cos

function StateDie:Enter(avatar, attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    self.super.Enter(self, avatar)

    avatar.stateDieInfo = {}
    avatar.stateDieInfo.finished = false
    avatar.stateDieInfo.attackerPos = attackerPos
    avatar.stateDieInfo.dieAnimation = dieAnimation
    avatar.stateDieInfo.dieAnimationParams = dieAnimationParams
    avatar.stateDieInfo.onDiedFunc = onDiedFunc
    local onDiedFuncArgs = {...}
    avatar.stateDieInfo.onDiedFuncArgs = onDiedFuncArgs

    avatar:GetVehicle():RemoveAllSteerings()

    if nil ~= avatar.owner then
        if BattleConstants.AvatarType.HERO == avatar.avatarType then
            avatar.owner.owner:Dispatch(BattleConstants.EventType.HERO_DIED, avatar)
        elseif BattleConstants.AvatarType.SOLDIER == avatar.avatarType then
            avatar.owner.owner:Dispatch(BattleConstants.EventType.SOLDIER_DIED, avatar)
        end
    end
    
    local onDiedFuncArgs = {...}
    local function OnDieFinished()
        avatar.stateDieInfo.finished = true

        if nil ~= onDiedFunc then onDiedFunc(unpack(onDiedFuncArgs)) end
    end
    
    local function PlayDieAction(callback)
        avatar:PlayAction_(BattleConstants.AvatarActionType.DIE, nil, function()
            local hideDuration
            if BattleConstants.AvatarType.HERO == avatar.avatarType then
                hideDuration = 0.6
            elseif BattleConstants.AvatarType.SOLDIER == avatar.avatarType then
                hideDuration = 0.3
            end

            avatar:FadeOut(hideDuration, callback)
        end)
    end
    
    if (BattleConstants.DieAnimation.BACK == dieAnimation or BattleConstants.DieAnimation.BOUNCE == dieAnimation) and nil ~= attackerPos then
        local dir = _pSub(avatar:GetWorldPosSandbox(), attackerPos)
        if 0 == dir.x and 0 == dir.y then
            dir = _p(_mathRandom() * 2 - 1, _mathRandom() * 2 - 1)
        else
            dir = _pMul(dir, 1 / _pGetLength(dir))
        end

        local duration = nil
        local dist
        if BattleConstants.DieAnimation.BACK == dieAnimation then
            duration = _mathRandom() * 0.1 + 0.05
            dist = dieAnimationParams.backDist
            if nil == dist or dist < 0 then
                dist = _mathRandom(20, 100)
            end
        elseif BattleConstants.DieAnimation.BOUNCE == dieAnimation then
            duration = _mathRandom() * 0.6 + 0.2
            dist = dieAnimationParams.bounceDist
            if nil == dist or dist < 0 then
                dist = _mathRandom(150, 200)
            end
        end

        avatar:MoveInSandbox(_pAdd(avatar:GetPosSandbox(), _pMul(dir, dist)), duration)
        
        if BattleConstants.DieAnimation.BOUNCE == dieAnimation then
            self:Bounce_(avatar, _mathRandom(80, 100), duration)
        end

        PlayDieAction(OnDieFinished)
    
    elseif BattleConstants.DieAnimation.CHAOS == dieAnimation then
        self:Chaos_(avatar, function()
            PlayDieAction(OnDieFinished)
        end)
    
    elseif BattleConstants.DieAnimation.ESCAPE == dieAnimation then
        local targetPos = avatar:GetPosSandbox()
        if BattleConstants.Side.ATT == avatar:GetSide() then
            targetPos.y = targetPos.y - 300
        elseif BattleConstants.Side.DEF == avatar:GetSide() then
            targetPos.y = targetPos.y + 300
        end
        local duration = 300 / avatar.moveSpeed / 1.5
        avatar:PlayMove_(targetPos, duration, nil, nil, true, false, function() avatar.actionName = BattleConstants.AvatarActionType.NONE end)
        
        avatar.stateDieInfo.fadeOutDelayCall = DelayCallMgr.DelayCall(BattleCls.CDispAvatar.FadeOut, duration - 0.3 > 0 and duration - 0.3 or 0.1, avatar, 0.3, function()
            avatar.stateDieInfo.fadeOutDelayCall = nil

            OnDieFinished()
        end)
    
    else
        PlayDieAction(OnDieFinished)
    end
end

function StateDie:Exit(avatar)
    if nil ~= avatar.stateDieInfo.bounceFuncChain then
        avatar.stateDieInfo.bounceFuncChain:Cancel()
        avatar.stateDieInfo.bounceFuncChain = nil
    end

    if nil ~= avatar.stateDieInfo.chaosFuncChain then
        avatar.stateDieInfo.chaosFuncChain:Cancel()
        avatar.stateDieInfo.chaosFuncChain = nil
    end

    if nil ~= avatar.stateDieInfo.fadeOutDelayCall then
        DelayCallMgr.CancelDelayCall(avatar.stateDieInfo.fadeOutDelayCall)
        avatar.stateDieInfo.fadeOutDelayCall = nil
    end

    avatar:StopMove_(true, false)
    avatar:StopAction_()
    avatar:StopJump(true)
    avatar:StopFade(true)

    local stateDieInfo = avatar.stateDieInfo
    avatar.stateDieInfo = {} 
    if false == stateDieInfo.finished then
        if nil ~= stateDieInfo.onDiedFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateDieInfo.onDiedFunc, stateDieInfo.onDiedFuncArgs)
            stateDieInfo.onDiedFunc(unpack(stateDieInfo.onDiedFuncArgs))
        end
    end

    avatar.stateDieInfo = {}

    self.super.Exit(self, avatar)
end

function StateDie:OnTelegram(avatar, msg, ...)
    if BattleConstants.ChangeStateTelegram.IDLE == msg then
        avatar:SkipIdle_(...)
    elseif BattleConstants.ChangeStateTelegram.MOVE == msg then
        avatar:SkipMove_(...)
    elseif BattleConstants.ChangeStateTelegram.CLOSE_ATT == msg then
        avatar:SkipCloseAttack_(...)
    elseif BattleConstants.ChangeStateTelegram.SHOOT == msg then
        avatar:SkipShoot_(...)
    elseif BattleConstants.ChangeStateTelegram.DIE == msg then
        assert(false)
    elseif BattleConstants.ChangeStateTelegram.HITTED == msg then
        avatar:SkipHitted_(...)
    elseif BattleConstants.ChangeStateTelegram.SKILL == msg then
        avatar:SkipSkill_(...)
    elseif BattleConstants.ChangeStateTelegram.SKILL_PREPARE == msg then
        avatar:SkipSkillPrepare_(...)
    else
        self.super.OnTelegram(self, avatar, msg, ...)
    end
end

--------------------------------------------------------

function StateDie:Skip(avatar, attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    if nil ~= onDiedFunc then onDiedFunc(...) end
end

--------------------------------------------------------

function StateDie:Chaos_(avatar, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    local function ChaosMove(callback)
        local targetPos = nil

        local function GenChaosTargetPos()
            local dir = _mathRandom(0, 355)
            local dis = _mathRandom(20, 40)
            targetPos = _pAdd(avatar:GetPosSandbox(), _pMul(_p(_mathCos(dir), _mathSin(dir)), dis))
        end

        GenChaosTargetPos()

        local troopDisplay = avatar.owner
        if nil ~= troopDisplay then
            if BattleConstants.AvatarType.SOLDIER == avatar.avatarType and false ~= avatar.stateDieInfo.dieAnimationParams.limitChaosPos then
                local heroPos = troopDisplay:GetAvatarPosInFormation(troopDisplay:GetHero())
                local genPosTimes = 1
                local GEN_POS_MAX_TIMES = 10
                if BattleConstants.Side.ATT == avatar:GetSide() then
                    while targetPos.y > heroPos.y and genPosTimes < GEN_POS_MAX_TIMES do
                        GenChaosTargetPos()
                        genPosTimes = genPosTimes + 1
                    end
                elseif BattleConstants.Side.DEF == avatar:GetSide() then
                    while targetPos.y < heroPos.y and genPosTimes < GEN_POS_MAX_TIMES do
                        GenChaosTargetPos()
                        genPosTimes = genPosTimes + 1
                    end
                end
            end
        end

        avatar:PlayMove_(targetPos, -1, nil, nil, true, false, callback)
    end

    for i = 1, _mathRandom(2, 4) do
        funcChain:PushFunc(ChaosMove)
    end

    avatar.stateDieInfo.chaosFuncChain = funcChain

    funcChain:Run(function()
        avatar.stateDieInfo.chaosFuncChain = nil
        
        if nil ~= callback then callback() end
    end)
end

function StateDie:Bounce_(avatar, bounceHeightMax, duration, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    local bounceTime = 2
    local bounceHeight
    for i = 1, bounceTime do
        bounceHeight = bounceHeightMax / bounceTime * (bounceTime + 1) - (bounceHeightMax / bounceTime) * i
        funcChain:PushFunc(BattleCls.CDispAvatar.Jump, avatar, bounceHeight, duration / bounceTime)
    end

    avatar.stateDieInfo.bounceFuncChain = funcChain

    funcChain:Run(function()
        avatar.stateDieInfo.bounceFuncChain = nil

        if nil ~= callback then callback() end
    end)
end

return StateDie