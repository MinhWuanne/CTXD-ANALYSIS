local StateHitted = class("StateHitted", BattleCls.CAvatarStateBase)

local _p = cc.p
local _pAdd = cc.pAdd
local _pSub = cc.pSub
local _pMul = cc.pMul
local _pGetLength = cc.pGetLength
local _mathRandom = math.random

function StateHitted:Enter(avatar, attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    self.super.Enter(self, avatar)

    avatar.stateHittedInfo = {}
    avatar.stateHittedInfo.finished = false
    avatar.stateHittedInfo.attackerPos = attackerPos
    avatar.stateHittedInfo.freezeDuration = freezeDuration
    avatar.stateHittedInfo.hittedAnimation = hittedAnimation
    avatar.stateHittedInfo.hittedAnimationParams = hittedAnimationParams
    avatar.stateHittedInfo.onHitFinishedFunc = onHitFinishedFunc
    local onHitFinishedFuncArgs = {...}
    avatar.stateHittedInfo.onHitFinishedFuncArgs = onHitFinishedFuncArgs

    local function OnHittedFinished()
        avatar.stateHittedInfo.finished = true

        avatar:PlayIdle()
        
        if nil ~= onHitFinishedFunc then onHitFinishedFunc(unpack(onHitFinishedFuncArgs)) end
    end

    local function Back(duration, ease, easeParams)
        local dir = _pSub(avatar:GetWorldPosSandbox(), attackerPos)
        if 0 == dir.x and 0 == dir.y then
            dir = _p(_mathRandom() * 2 - 1, _mathRandom() * 2 - 1)
        else
            dir = _pMul(dir, 1 / _pGetLength(dir))
        end

        local dist = hittedAnimationParams.backDist or _mathRandom(20, 100)
        avatar:MoveInSandbox(_pAdd(avatar:GetPosSandbox(), _pMul(dir, dist)), duration, ease, easeParams)
    end

    local function Fly(duration)
        local height = hittedAnimationParams.height or _mathRandom(100, 150)
        avatar:Jump(height, duration)
    end

    if BattleConstants.HittedAnimation.BACK == hittedAnimation and nil ~= attackerPos then
        Back(0.05)

    elseif BattleConstants.HittedAnimation.FLY == hittedAnimation then
        if nil ~= attackerPos then
            Back(0.2, "DoEaseOut", {3})
        end

        Fly(0.2)
    end

    if nil == freezeDuration or freezeDuration <= 0 then
        avatar:PlayAction_(BattleConstants.AvatarActionType.HITTED, nil, OnHittedFinished)
    
    else
        local function Freeze()
            avatar.action:Pause()
            avatar.stateHittedInfo.hittedFreezeDelayCall = DelayCallMgr.DelayCall(function()
                avatar.stateHittedInfo.hittedFreezeDelayCall = nil
                avatar.action:Play()
            end, freezeDuration)
        end

        avatar:PlayAction_(BattleConstants.AvatarActionType.HITTED, Freeze, OnHittedFinished)
    end
end

function StateHitted:Exit(avatar)
    avatar:StopMoveInSandbox()
    avatar:StopAction_()

    if nil ~= avatar.stateHittedInfo.hittedFreezeDelayCall then
        DelayCallMgr.CancelDelayCall(avatar.stateHittedInfo.hittedFreezeDelayCall)
        avatar.stateHittedInfo.hittedFreezeDelayCall = nil
    end

    local stateHittedInfo = avatar.stateHittedInfo
    avatar.stateHittedInfo = {} 
    if false == stateHittedInfo.finished then
        if nil ~= stateHittedInfo.onHitFinishedFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateHittedInfo.onHitFinishedFunc, stateHittedInfo.onHitFinishedFuncArgs)
            stateHittedInfo.onHitFinishedFunc(unpack(stateHittedInfo.onHitFinishedFuncArgs))
        end
    end

    self.super.Exit(self, avatar)
end

function StateHitted:OnTelegram(avatar, msg, ...)
    self.super.OnTelegram(self, avatar, msg, ...)
end

--------------------------------------------------------

function StateHitted:Skip(avatar, attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    if nil ~= onHitFinishedFunc then onHitFinishedFunc(...) end
end

return StateHitted