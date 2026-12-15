local BCShielderFirePlayer = class("BCShielderFirePlayer", BattleCls.CBCHeroShieldersMaskedPlayer)

function BCShielderFirePlayer:Play_(showText)
    BattleCls.CBCHeroShieldersMaskedPlayer.Play_(self, showText)

    if self.buffCmd.broken then
        self:FadeOut_(0)
    end
end

function BCShielderFirePlayer:OnBreaking(onBreakingFunc)
    if self.played then
        self:FadeOut_(0)
    end

    self.troopEntity:GetDisplay():GetHero():PlayEffectsByConfig(
        self.buffEffectsInfo.shielderBreak, self.troopEntity:GetSide(), BattleConstants.TROOP_LOC_NONE, onBreakingFunc)
end

function BCShielderFirePlayer:GetBreakHitInfo()
    local info = self.buffEffectsInfo.shielderBreakSplash

    info.attackerPosAbsolute = self.troopEntity:GetDisplay():GetHero():GetWorldPosSandbox()

    return info
end

return BCShielderFirePlayer