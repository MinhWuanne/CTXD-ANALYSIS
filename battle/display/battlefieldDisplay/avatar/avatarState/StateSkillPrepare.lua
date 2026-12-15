local StateSkillPrepare = class("StateSkillPrepare", BattleCls.CAvatarStateBase)

function StateSkillPrepare:Enter(avatar, onPrepareFinishedFunc)
    self.super.Enter(self, avatar)

    avatar.stateSkillPrepareInfo = {}
    avatar.stateSkillPrepareInfo.finished = false
    avatar.stateSkillPrepareInfo.onPrepareFinishedFunc = onPrepareFinishedFunc

    local function OnReleaseFinished()
        avatar.stateSkillPrepareInfo.finished = true

        avatar:PlayIdle()

        if nil ~= onPrepareFinishedFunc then onPrepareFinishedFunc() end
    end

    avatar:PlayAction_(BattleConstants.AvatarActionType.SKILL_PREPARE, nil, OnReleaseFinished)
end

function StateSkillPrepare:Exit(avatar)
    avatar:StopAction_()

    local stateSkillPrepareInfo = avatar.stateSkillPrepareInfo
    avatar.stateSkillPrepareInfo = {}

    if false == stateSkillPrepareInfo.finished then
        if nil ~= stateSkillPrepareInfo.onPrepareFinishedFunc then
--            avatar.stateMachine:SetStateChangedFuncWithParams(stateSkillPrepareInfo.onPrepareFinishedFunc)
            stateSkillPrepareInfo.onPrepareFinishedFunc()
        end
    end

    self.super.Exit(self, avatar)
end

function StateSkillPrepare:OnTelegram(avatar, msg, ...)
    self.super.OnTelegram(self, avatar, msg, ...)
end

--------------------------------------------------------

function StateSkillPrepare:Skip(avatar, onReleaseFinishedFunc)
    if nil ~= onReleaseFinishedFunc then onReleaseFinishedFunc() end
end


return StateSkillPrepare