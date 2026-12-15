local PlayerQiaoShanZhenHuEvolvation1 = class("PlayerQiaoShanZhenHuEvolvation1", BattleCls.CPlayerXuChuSkill)

function PlayerQiaoShanZhenHuEvolvation1:OnInfoEvent_(eventName, params, callback)
    if "EVOLVE" == eventName then
        self:Evolve_(callback)
    else
        BattleCls.CPlayerXuChuSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerQiaoShanZhenHuEvolvation1:Evolve_(callback)
    local function IsEvolveAct(act)
        if  (BattleConstants.ActType.ADD_BUFF == act.type or BattleConstants.ActType.MODIFY_BUFF == act.type) and
            act.srcTroop == self.act.srcTroop and not act.started
        then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdType.STATUS == buffCmd.type and BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
                    return true
                end
            end
        end

        return false
    end

    self:PlayChildActs_(self.act:SearchActChildren(function(act)
        return IsEvolveAct(act)
    end), callback)
end

return PlayerQiaoShanZhenHuEvolvation1