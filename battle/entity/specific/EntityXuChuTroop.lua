local EntityXuChuTroop = class("EntityXuChuTroop", BattleCls.CEntityCloseTroop, BattleCls.CEntityEvolvableTroopExtend)

function EntityXuChuTroop:Init(troop)
    BattleCls.CEntityEvolvableTroopExtend.Init(self)
    assert(not troop.isRangeTroop)
    BattleCls.CEntityCloseTroop.Init(self, troop, BattleCls.CDispXuChuTroop)

    self:UpdateEvolvation(false)
    self:DoSetEvolvationAndRePreloadSkillRes_()
end

function EntityXuChuTroop:Dispose()
    BattleCls.CEntityCloseTroop.Dispose(self)
    BattleCls.CEntityEvolvableTroopExtend.Dispose(self)
end

function EntityXuChuTroop:GetSkillInfo_(skillType, skillId)
    if -1 == self.evolvationLevel then return {} end
    
    local skillInfo = BattleCls.CEntityCloseTroop.GetSkillInfo_(self, skillType, skillId)

    if self.evolvationLevel >= 2 then
        skillInfo = skillInfo[2]
    else
        skillInfo = skillInfo[1]
    end

    return skillInfo
end

function EntityXuChuTroop:StartTurn(skillType, skillId)
    BattleCls.CEntityCloseTroop.StartTurn(self, skillType, skillId)
    
    -- if buff expired, res should be reloaded before ultimate skill and ordinary skill, so check it
    self:DoSetEvolvationAndRePreloadSkillRes_()
end

function EntityXuChuTroop:FinishTurn(skillType, skillId)
    BattleCls.CEntityCloseTroop.FinishTurn(self, skillType, skillId)

    -- reload res after ultimate skill
    if BattleConstants.SkillId.QIAO_SHAN_ZHEN_HU == skillId then
        self:DoSetEvolvationAndRePreloadSkillRes_()
    end
end

return EntityXuChuTroop