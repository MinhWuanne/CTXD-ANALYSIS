local PlayerTianJingDiDong = class("PlayerTianJingDiDong", BattleCls.CPlayerCommonSkill)

function PlayerTianJingDiDong:OnInfoEvent_(eventName, params, callback)
    if "PULL_TROOP" == eventName then
        self:PullTroop_(params.loc, callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerTianJingDiDong:PullTroop_(loc, callback)
    local pullActs = self.act:SearchActChildren(function(act)
        if BattleConstants.ActType.ADD_BUFF == act.type and loc == act.srcTroop and not act.started then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.SHIFT_LOC == buffCmd.status then
                    return true
                end
            end
        end
        return false
    end)

    self:PlayChildActs_(pullActs, callback, function(troopEntity, callback)
        troopEntity:GetDisplay():MoveInSandbox(BattleConfig.GetTroopPos(troopEntity:GetData().loc), 1.2, "DoEaseInOut", {3}, callback)
    end)
end

return PlayerTianJingDiDong