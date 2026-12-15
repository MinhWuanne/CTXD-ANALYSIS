local StateIdle = class("StateIdle", BattleCls.CAvatarStateBase)

local _pDistanceSQ = cc.pDistanceSQ

function StateIdle:Enter(avatar)
    self.super.Enter(self, avatar)

    local troopDisplay = avatar.owner
    if nil ~= troopDisplay and troopDisplay:IsAvatarInFormation(avatar, true) then
        local formationPos = troopDisplay:GetAvatarPosInFormation(avatar)
        if _pDistanceSQ(formationPos, avatar:GetPosSandbox()) > 1 then
            avatar:PlayMove(formationPos, -1, nil, nil, true, false)
        else
            avatar:PlayAction_(BattleConstants.AvatarActionType.IDLE)
        end
    else
        avatar:PlayAction_(BattleConstants.AvatarActionType.IDLE)
    end
end

function StateIdle:Exit(avatar)
    self.super.Exit(self, avatar)
end

function StateIdle:OnTelegram(avatar, msg, ...)
    self.super.OnTelegram(self, avatar, msg, ...)
end

--------------------------------------------------------

function StateIdle:Skip(avatar)
    
end

return StateIdle