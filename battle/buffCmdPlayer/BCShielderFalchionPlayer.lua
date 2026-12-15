local BCShielderFalchionPlayer = class("BCShielderFalchionPlayer", BattleCls.CBCHeroShieldersRotatingPlayer)

function BCShielderFalchionPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCHeroShieldersRotatingPlayer.Play_(self, showText, self.buffCmd.level)
end

function BCShielderFalchionPlayer:PlayModified(callback)
    if not self.played then
        if nil ~= callback then callback() end
        return
    end

    if self.buffCmd.level > #self.shielders then
        self:UpdateSupplemented_(self.buffCmd.level)
    elseif self.buffCmd.level < #self.shielders then
        self:UpdateConsumed_(self.buffCmd.level)
    end

    if nil ~= callback then callback() end
end

return BCShielderFalchionPlayer