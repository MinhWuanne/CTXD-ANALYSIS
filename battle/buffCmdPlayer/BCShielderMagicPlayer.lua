local BCShielderMagicPlayer = class("BCShielderMagicPlayer", BattleCls.CBCHeroShieldersRotatingPlayer)

function BCShielderMagicPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCHeroShieldersRotatingPlayer.Play_(self, showText, self.buffCmd.level)

    if self.buffCmd.broken then
        self:FadeOut_(0)
    end
end

function BCShielderMagicPlayer:OnDamageReduced(damage, damageType, firstOfMulti)
    if not self.played then return end

    if firstOfMulti and #self.shielders > self.buffCmd.level then
        self:UpdateConsumed_(self.buffCmd.level)
    end
end

function BCShielderMagicPlayer:OnBreaking(onBreakingFunc)
    if self.played then
        self:FadeOut_(0)
    end

    self.troopEntity:GetDisplay():GetHero():PlayEffectsByConfig(
        self.buffEffectsInfo.shielderBreak, self.troopEntity:GetSide(), BattleConstants.TROOP_LOC_NONE, onBreakingFunc)
end

function BCShielderMagicPlayer:OnBuffStackChanged()
    local maxLevel = -1

    for uId, buff in pairs(self.troopEntity:GetData().buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if buffCmd.status == self.buffCmd.status and buffCmd.level > maxLevel then
                maxLevel = buffCmd.level
            end
        end
    end

    self.buffCmd.level = maxLevel

    if self.buffCmd.level > #self.shielders then
        self:UpdateSupplemented_(self.buffCmd.level)
    else
        self:UpdateConsumed_(self.buffCmd.level)
    end
end

function BCShielderMagicPlayer:GetBreakHitInfo()
    local info = self.buffEffectsInfo.shielderBreakSplash

    info.attackerPosAbsolute = self.troopEntity:GetDisplay():GetHero():GetWorldPosSandbox()

    return info
end

return BCShielderMagicPlayer