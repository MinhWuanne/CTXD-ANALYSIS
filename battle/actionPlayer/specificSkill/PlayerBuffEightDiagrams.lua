local PlayerBuffEightDiagrams = class("PlayerBuffEightDiagrams", BattleCls.CPlayerCommonSkill)

function PlayerBuffEightDiagrams:SetSkillInfo_()
    self.skillInfo = self.troopEntity:GetSkillInfo_(self.act.skillType, self.act.skillId)
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId
end

function PlayerBuffEightDiagrams:OnInfoEvent_(eventName, params, callback)
    if "EVOLVE_EIGHT_DIAGRAMS" == eventName then
        self:EvolveEightDiagrams_(function()
            local troopsLocUpModal = table.mergeArray(table.mergeArray(table.copy(self.friendLocs), self.enemyLocs), {self.act.srcTroop})
            for _, loc in pairs(troopsLocUpModal) do
                BattleStage.AddTroopUpModal(loc)
            end
            
            if nil ~= callback then callback() end
        end)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerBuffEightDiagrams:EvolveEightDiagrams_(callback)
    local function IsEvolveAct(act)
        if  BattleConstants.ActType.MODIFY_BUFF == act.type and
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

function PlayerBuffEightDiagrams:Prepare_(callback)
    if self.act.showPrepare then
        BattleCls.CPlayerCommonSkill.Prepare_(self, callback)
    elseif nil ~= callback then
        callback()
    end
end

function PlayerBuffEightDiagrams:Finish_(callback)
    if self.act.showFinish then
        BattleCls.CPlayerCommonSkill.Finish_(self, callback)
    elseif nil ~= callback then
        callback()
    end
end

return PlayerBuffEightDiagrams
