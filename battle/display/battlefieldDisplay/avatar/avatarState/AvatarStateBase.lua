local AvatarStateBase = class("AvatarStateBase", BattleCls.CAvatarStateBase)

function AvatarStateBase:Enter(avatar)
    BattleHelper.Trace(self.__cname .. ": Enter " .. avatar:GetLoc() .. "-" .. avatar.soldierIdx, nil, BattleConstants.LogLevel.VERBOSE)

    BattleCls.CState.Enter(self, avatar)
end

function AvatarStateBase:Exit(avatar)
    BattleHelper.Trace(self.__cname .. ": Exit " .. avatar:GetLoc() .. "-" .. avatar.soldierIdx, nil, BattleConstants.LogLevel.VERBOSE)

    BattleCls.CState.Exit(self, avatar)
end

function AvatarStateBase:Update(avatar, delta)
    BattleCls.CState.Update(self, avatar, delta)
end

function AvatarStateBase:OnTelegram(avatar, msg, ...)
    if BattleConstants.ChangeStateTelegram.IDLE == msg then
        avatar:ChangeStateIdle_(...)
    elseif BattleConstants.ChangeStateTelegram.MOVE == msg then
        avatar:ChangeStateMove_(...)
    elseif BattleConstants.ChangeStateTelegram.CLOSE_ATT == msg then
        avatar:ChangeStateCloseAttack_(...)
    elseif BattleConstants.ChangeStateTelegram.SHOOT == msg then
        avatar:ChangeStateShoot_(...)
    elseif BattleConstants.ChangeStateTelegram.DIE == msg then
        avatar:ChangeStateDie_(...)
    elseif BattleConstants.ChangeStateTelegram.REVIVE == msg then
        avatar:ChangeStateRevive_(...)
    elseif BattleConstants.ChangeStateTelegram.HITTED == msg then
        avatar:ChangeStateHitted_(...)
    elseif BattleConstants.ChangeStateTelegram.SKILL == msg then
        avatar:ChangeStateSkill_(...)
    elseif BattleConstants.ChangeStateTelegram.SKILL_PREPARE == msg then
        avatar:ChangeStateSkillPrepare_(...)
    else
        BattleCls.CState.OnTelegram(self, avatar, msg, ...)
    end
end

return AvatarStateBase
