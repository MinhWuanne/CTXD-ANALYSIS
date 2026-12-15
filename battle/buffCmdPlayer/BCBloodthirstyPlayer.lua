local BCBloodthirstyPlayer = class("BCBloodthirstyPlayer", BattleCls.CBCStatusPlayer)

function BCBloodthirstyPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCStatusPlayer.Play_(self, showText)

    self.troopEntity:GetDisplay():GetHero():SetCrazy(self:IsCrazy_(), showText)
end

function BCBloodthirstyPlayer:OnBuffStackChanged()
    if not self.played then return end

    self.troopEntity:GetDisplay():GetHero():SetCrazy(self:IsCrazy_(), true, callback)
end

function BCBloodthirstyPlayer:IsCrazy_()
    return self.troopEntity:GetBuffStatusStack(self.buffCmd.status) >= 5
end

return BCBloodthirstyPlayer