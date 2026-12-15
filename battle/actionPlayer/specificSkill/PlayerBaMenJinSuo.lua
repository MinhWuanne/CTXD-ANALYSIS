-- 八门金锁 根据技能效果播放不同的受击动画
local PlayerBaMenJinSuo = class("PlayerBaMenJinSuo", BattleCls.CPlayerCommonSkill)

function PlayerBaMenJinSuo:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = true
    self.autoRunBuffFriendsBySkillInfo = true

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerBaMenJinSuo:PlayHittedEffectsForTroop_(loc)
    self.skillInfo.hitEffects = self:GetHittedEffects_(loc)
    BattleCls.CPlayerAbstractSkill.PlayHittedEffectsForTroop_(self, loc)
end

function PlayerBaMenJinSuo:GetHittedEffects_(loc)
    local actGroup = self.actGroupsOfEnemies[loc]
    for _, act in pairs(actGroup.acts) do
        if BattleConstants.ActType.SP == act.type then
            return self.skillInfo.hittedWithSP
        elseif BattleConstants.ActType.ADD_BUFF == act.type then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdStatusType.STUN == buffCmd.status then
                    return self.skillInfo.hittedWithStun
                end
            end
        end
    end
    return self.skillInfo.hittedWithHurt
end

return PlayerBaMenJinSuo