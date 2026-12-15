local BCShielderKanPlayer = class("BCShielderKanPlayer", BattleCls.CBCHeroShieldersRotatingPlayer)

function BCShielderKanPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCHeroShieldersRotatingPlayer.Play_(self, showText, self.troopEntity:GetBuffStatusStack(self.buffCmd.status))
end

function BCShielderKanPlayer:OnBuffStackChanged()
    if not self.played then return end

    local stack = self.troopEntity:GetBuffStatusStack(self.buffCmd.status)
    if stack > #self.shielders then
        self:UpdateSupplemented_(stack)
    elseif stack < #self.shielders then
        self:UpdateConsumed_(stack)
    end
end

return BCShielderKanPlayer