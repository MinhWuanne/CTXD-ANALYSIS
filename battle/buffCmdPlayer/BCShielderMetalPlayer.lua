local BCShielderMetalPlayer = class("BCShielderMetalPlayer", BattleCls.CBCHeroShieldersRotatingPlayer)

function BCShielderMetalPlayer:Play_(showText)
    assert(not self.played)
    
    BattleCls.CBCHeroShieldersRotatingPlayer.Play_(self, showText, self.buffCmd.level)
end

function BCShielderMetalPlayer:OnDamageReduced(damage, damageType, firstOfMulti)
    if not self.played then return end
    
    if firstOfMulti and #self.shielders > self.buffCmd.level then
        self:UpdateConsumed_(self.buffCmd.level)
    end
end

return BCShielderMetalPlayer