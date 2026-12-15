local BCMarkAoXiaoSiFangPlayer = class("BCMarkAoXiaoSiFangPlayer", BattleCls.CBCStatusPlayer)

function BCMarkAoXiaoSiFangPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCStatusPlayer.Play_(self, showText)

    if not self.troopEntity:GetData().isSoldierTroop then
        self.markNode = self.effectsOnHero[BattleConstants.EffectLayer.UPPER][1]
    else
        self.markNode = self.effectsOnTroop[BattleConstants.EffectLayer.UPPER][1]
    end
    assert(nil ~= self.markNode and "number" ~= type(self.markNode))

    self:UpdateMarkRound_()
end

function BCMarkAoXiaoSiFangPlayer:Dispose()
    self.markNode = nil

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCMarkAoXiaoSiFangPlayer:OnBuffRoundAdded()
    if not self.played then return end
    
    self:UpdateMarkRound_()
end

function BCMarkAoXiaoSiFangPlayer:UpdateMarkRound_()
    local roundLeft = self.buffCmd.buff.roundTotal - self.buffCmd.buff.roundCurrent

    if roundLeft <= 1 then
        self.markNode:GetNodeBattlefield():SetDragonBones(self.buffEffectsInfo.levels[1])
    elseif 2 == roundLeft then
        self.markNode:GetNodeBattlefield():SetDragonBones(self.buffEffectsInfo.levels[2])
    elseif roundLeft >= 3 then
        self.markNode:GetNodeBattlefield():SetDragonBones(self.buffEffectsInfo.levels[3])
    end
end

return BCMarkAoXiaoSiFangPlayer