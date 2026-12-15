local StateRevive = class("StateRevive", BattleCls.CAvatarStateBase)

function StateRevive:Enter(avatar, onRevivedFunc, ...)
    self.super.Enter(self, avatar)

    avatar.stateReviveInfo = {}
    avatar.stateReviveInfo.finished = false
    avatar.stateReviveInfo.onRevivedFunc = onRevivedFunc
    local onRevivedFuncArgs = {...}
    avatar.stateReviveInfo.onRevivedFuncArgs = onRevivedFuncArgs

    if nil ~= avatar.owner then
        if BattleConstants.AvatarType.HERO == avatar.avatarType then
            avatar.owner.owner:Dispatch(BattleConstants.EventType.HERO_REVIVED, avatar)
        elseif BattleConstants.AvatarType.SOLDIER == avatar.avatarType then
            avatar.owner.owner:Dispatch(BattleConstants.EventType.SOLDIER_REVIVED, avatar)
        end
    end

    local function OnReviveFinished()
        avatar.stateReviveInfo.finished = true

        avatar:PlayIdle()

        if nil ~= onRevivedFunc then onRevivedFunc(unpack(onRevivedFuncArgs)) end
    end
    
    avatar:SetAlpha(0)
    avatar:FadeIn(0.3, OnReviveFinished)

    avatar:PlayAction_(BattleConstants.AvatarActionType.IDLE)
end

function StateRevive:Exit(avatar)
    avatar:StopFade(true)
    avatar:SetAlpha(255)

    local stateReviveInfo = avatar.stateReviveInfo
    avatar.stateReviveInfo = {}

    if false == stateReviveInfo.finished then
        if nil ~= stateReviveInfo.onRevivedFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateReviveInfo.onRevivedFunc, stateReviveInfo.onRevivedFuncArgs)
            stateReviveInfo.onRevivedFunc(unpack(stateReviveInfo.onRevivedFuncArgs))
        end
    end


    self.super.Exit(self, avatar)
end

function StateRevive:OnTelegram(avatar, msg, ...)
    self.super.OnTelegram(self, avatar, msg, ...)
end

--------------------------------------------------------

function StateRevive:Skip(avatar, onRevivedFunc, ...)
    if nil ~= onRevivedFunc then onRevivedFunc(...) end
end

return StateRevive