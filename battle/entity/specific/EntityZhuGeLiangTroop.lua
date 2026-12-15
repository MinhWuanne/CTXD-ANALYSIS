local EntityZhuGeLiangTroop = class("EntityZhuGeLiangTroop", BattleCls.CEntityCloseTroop, BattleCls.CEntityEvolvableTroopExtend)

function EntityZhuGeLiangTroop:Init(troop)
    BattleCls.CEntityEvolvableTroopExtend.Init(self)
    assert(not troop.isRangeTroop)
    BattleCls.CEntityCloseTroop.Init(self, troop, BattleCls.CDispZhuGeLiangTroop)

    self:UpdateEvolvation(false)
    self:DoSetEvolvationAndRePreloadSkillRes_()
end

function EntityZhuGeLiangTroop:Dispose()
    BattleCls.CEntityCloseTroop.Dispose(self)
    BattleCls.CEntityEvolvableTroopExtend.Dispose(self)
end

function EntityZhuGeLiangTroop:GetSkillInfo_(skillType, skillId)
    if -1 == self.evolvationLevel then
        return {}
    end

    return BattleCls.CEntityCloseTroop.GetSkillInfo_(self, BattleConstants.SkillType.EIGHT_DIAGRAMS, skillId)[self.evolvationLevel]
end

function EntityZhuGeLiangTroop:StartTurn(skillType, skillId)
    BattleCls.CEntityCloseTroop.StartTurn(self, skillType, skillId)

    -- reload res of level-1 when ultimate skill
    if BattleConstants.SkillType.ULTIMATE == skillType then
        self:DoSetEvolvationAndRePreloadSkillRes_(0)
    end
end

function EntityZhuGeLiangTroop:FinishTurn(skillType, skillId)
    BattleCls.CEntityCloseTroop.FinishTurn(self, skillType, skillId)

    -- reload res after eight diagrams skill
    if BattleConstants.SkillType.EIGHT_DIAGRAMS == skillType then
        self:DoSetEvolvationAndRePreloadSkillRes_()
    end
end

return EntityZhuGeLiangTroop