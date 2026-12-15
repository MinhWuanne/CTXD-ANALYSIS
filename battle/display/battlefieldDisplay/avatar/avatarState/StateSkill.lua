local StateSkill = class("StateSkill", BattleCls.CAvatarStateBase)

function StateSkill:Enter(avatar, onReleasingFunc, onReleaseFinishedFunc)
    self.super.Enter(self, avatar)

    avatar.stateSkillInfo = {}
--  avatar.stateSkillInfo.released = false
    avatar.stateSkillInfo.finished = false
--  avatar.stateSkillInfo.onReleasingFunc = onReleasingFunc
    avatar.stateSkillInfo.onReleaseFinishedFunc = onReleaseFinishedFunc
    
    avatar.stateSkillInfo.dieParams = nil

    local function OnReleasing(event)
--      avatar.stateSkillInfo.released = true
        
        if nil ~= onReleasingFunc then onReleasingFunc(event) end
    end

    local function OnReleaseFinished()
        avatar.stateSkillInfo.finished = true

        if nil ~= avatar.stateSkillInfo.dieParams then
            local dieParams = avatar.stateSkillInfo.dieParams
            avatar.stateSkillInfo.dieParams = nil
            avatar:PlayDie(unpack(dieParams))
        else
            avatar:PlayIdle()
        end

        if nil ~= onReleaseFinishedFunc then onReleaseFinishedFunc() end
    end

    avatar:PlayAction_(BattleConstants.AvatarActionType.SKILL, OnReleasing, OnReleaseFinished)
end

function StateSkill:Exit(avatar)
    avatar:StopAction_()

    local stateSkillInfo = avatar.stateSkillInfo
    avatar.stateSkillInfo = {}

--  if false == stateSkillInfo.released and false == stateSkillInfo.finished then
--      if nil ~= stateSkillInfo.onReleasingFunc then
--          stateSkillInfo.onReleasingFunc()
--      end
--  end
    if false == stateSkillInfo.finished then
        
        if nil ~= stateSkillInfo.onReleaseFinishedFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateSkillInfo.onReleaseFinishedFunc)
            stateSkillInfo.onReleaseFinishedFunc()
        end
    end

    self.super.Exit(self, avatar)
end

function StateSkill:OnTelegram(avatar, msg, ...)
    if false == avatar.stateSkillInfo.finished then
        if BattleConstants.ChangeStateTelegram.HITTED == msg then
            avatar:SkipHitted_(...)
        elseif BattleConstants.ChangeStateTelegram.DIE == msg then
            avatar.stateSkillInfo.dieParams = {...}
        else
            self.super.OnTelegram(self, avatar, msg, ...)
        end

    else
        self.super.OnTelegram(self, avatar, msg, ...)
    end
end

--------------------------------------------------------

function StateSkill:Skip(avatar, onReleasingFunc, onReleaseFinishedFunc)
--    if nil ~= onReleasingFunc then onReleasingFunc() end
    if nil ~= onReleaseFinishedFunc then onReleaseFinishedFunc() end
end


return StateSkill