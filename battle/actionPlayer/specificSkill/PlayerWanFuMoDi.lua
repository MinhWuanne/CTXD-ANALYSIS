local PlayerWanFuMoDi = class("PlayerWanFuMoDi", BattleCls.CPlayerCommonSkill)

function PlayerWanFuMoDi:OnInfoEvent_(eventName, params, callback)
    if "TAUNT" == eventName then
        self:Taunt_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerWanFuMoDi:Taunt_(callback)
    local function IsTauntAct(act)
        if  BattleConstants.ActType.ADD_BUFF == act.type and
            act.srcTroop == self.act.srcTroop and not act.started
        then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.TAUNT == buffCmd.status then
                    return true
                end
            end
        end

        return false
    end

    self:PlayChildActs_(self.act:SearchActChildren(function(act)
        return IsTauntAct(act)
    end), callback)
end

return PlayerWanFuMoDi