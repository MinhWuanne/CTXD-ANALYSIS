local ActGemDamage = class("ActGemDamage", BattleCls.CActBase)

function ActGemDamage:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.GEM_DAMAGE
end

return ActGemDamage