local ActDie = class("ActDie", BattleCls.CActBase)

function ActDie:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.DIE

    self.specialEffects = {}
    if data["execute"] then
        table.insert(self.specialEffects, BattleConstants.HitSkillInfo.EXECUTE)
    end
end

return ActDie