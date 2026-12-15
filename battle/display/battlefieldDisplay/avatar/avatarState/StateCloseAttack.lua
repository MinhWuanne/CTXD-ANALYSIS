local StateCloseAttack = class("StateCloseAttack", BattleCls.CAvatarStateBase)

function StateCloseAttack:Enter(avatar, onAttackingFunc, onAttackFinishedFunc)
    self.super.Enter(self, avatar)

    avatar.closeAttackInfo = {}
    avatar.closeAttackInfo.attacked = false
    avatar.closeAttackInfo.finished = false
    avatar.closeAttackInfo.onAttackingFunc = onAttackingFunc
    avatar.closeAttackInfo.onAttackFinishedFunc = onAttackFinishedFunc

    local function OnAttacking(event)
        avatar.closeAttackInfo.attacked = true
        
        if nil ~= onAttackingFunc then onAttackingFunc(event) end
    end

    local function OnAttackFinished()
        avatar.closeAttackInfo.finished = true

        avatar:PlayIdle()

        if nil ~= onAttackFinishedFunc then onAttackFinishedFunc() end
    end

    avatar:PlayAction_(BattleConstants.AvatarActionType.ATTACK, OnAttacking, OnAttackFinished)
end

function StateCloseAttack:Exit(avatar)
    avatar:StopAction_()

    local closeAttackInfo = avatar.closeAttackInfo
    avatar.closeAttackInfo = {}

    if false == closeAttackInfo.attacked and false == closeAttackInfo.finished then
        if nil ~= closeAttackInfo.onAttackingFunc then
            closeAttackInfo.onAttackingFunc()
        end
    end

    if false == closeAttackInfo.finished then
        if nil ~= closeAttackInfo.onAttackFinishedFunc then 
--            avatar.stateMachine:SetStateChangedFuncWithParams(closeAttackInfo.onAttackFinishedFunc)
            closeAttackInfo.onAttackFinishedFunc()
        end
    end

    self.super.Exit(self, avatar)
end

function StateCloseAttack:OnTelegram(avatar, msg, ...)
    if BattleConstants.AvatarActionType.HITTED == msg and BattleConstants.AvatarType.HERO == avatar.avatarType then
        avatar:SkipHitted_(...)
    else
        self.super.OnTelegram(self, avatar, msg, ...)
    end
end

--------------------------------------------------------

function StateCloseAttack:Skip(avatar, onAttackingFunc, onAttackFinishedFunc)
    if nil ~= onAttackingFunc then onAttackingFunc() end
    if nil ~= onAttackFinishedFunc then onAttackFinishedFunc() end
end

return StateCloseAttack