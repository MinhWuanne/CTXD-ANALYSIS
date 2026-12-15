local StateMove = class("StateMove", BattleCls.CAvatarStateBase)

function StateMove:Enter(avatar, targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    self.super.Enter(self, avatar)
    
    avatar.stateMoveInfo = {}
    avatar.stateMoveInfo.finished = false
    avatar.stateMoveInfo.targetPos = targetPos
    avatar.stateMoveInfo.duration = duration
    avatar.stateMoveInfo.timeEscaped = 0
    avatar.stateMoveInfo.ease = ease
    avatar.stateMoveInfo.easeParams = easeParams
    avatar.stateMoveInfo.playMoveAction = playMoveAction
    avatar.stateMoveInfo.skillingMove = skillingMove
    avatar.stateMoveInfo.onArrivedFunc = onArrivedFunc
    local onArrivedFuncArgs = {...}
    avatar.stateMoveInfo.onArrivedFuncArgs = onArrivedFuncArgs

    if nil ~= targetPos then
        local function OnMoveOver()
            avatar.stateMoveInfo.finished = true

            avatar:ResetDir()
            avatar:PlayIdle()

            if nil ~= onArrivedFunc then onArrivedFunc(unpack(onArrivedFuncArgs)) end
        end

        avatar:PlayMove_(targetPos, duration, ease, easeParams, true, skillingMove, OnMoveOver)

    else
        if true == skillingMove then
            avatar:PlayAction_(BattleConstants.AvatarActionType.SKILL_MOVE)
        else
            avatar:PlayAction_(BattleConstants.AvatarActionType.MOVE)
        end
        avatar.stateMoveInfo.finished = true

        if nil ~= onArrivedFunc then onArrivedFunc(...) end
    end
end

function StateMove:Update(avatar, delta)
    self.super.Update(self, avatar, delta)

    avatar.stateMoveInfo.timeEscaped = avatar.stateMoveInfo.timeEscaped + delta
end

function StateMove:Exit(avatar)
    local stateMoveInfo = avatar.stateMoveInfo
    avatar.stateMoveInfo = {}

    if false == stateMoveInfo.finished then
        avatar:ResetDir()
        avatar:StopMove_(true, avatar.stateMoveInfo.playMoveAction)

        if nil ~= stateMoveInfo.onArrivedFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateMoveInfo.onArrivedFunc, stateMoveInfo.onArrivedFuncArgs)
            stateMoveInfo.onArrivedFunc(unpack(stateMoveInfo.onArrivedFuncArgs))
        end
    end

    self.super.Exit(self, avatar)
end

function StateMove:OnTelegram(avatar, msg, ...)
    self.super.OnTelegram(self, avatar, msg, ...)
end

--------------------------------------------------------

function StateMove:Skip(avatar, targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
--    if nil ~= targetPos then
--        avatar:SetPosSandbox(targetPos)
--    end
    if nil ~= onArrivedFunc then onArrivedFunc(...) end
end

return StateMove