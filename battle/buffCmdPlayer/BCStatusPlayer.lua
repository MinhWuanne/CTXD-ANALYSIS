local BCStatusPlayer = class("BCStatusPlayer", BattleCls.CBuffCmdAbstractPlayer)

function BCStatusPlayer:Play_(showText)
    assert(not self.played)

    if false ~= showText then
        self:PlayText()
    end

    BattleCls.CBuffCmdAbstractPlayer.Play_(self)
end

function BCStatusPlayer:PlayText()
    local troopDisplay = self.troopEntity:GetDisplay()
    local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.BUFF_STATUS)

    local showTextNodeOnHero = troopDisplay.showTextNodeOnHero
    troopDisplay.showTextNodeOnHero = true
    textNode:Show(troopDisplay:GetShowTextPos(), self.buffCmd.status, 2, troopDisplay:GetShowTextOwner())
    troopDisplay.showTextNodeOnHero = showTextNodeOnHero
end

function BCStatusPlayer:PlayModified(callback)
    if nil ~= callback then callback() end
end

-- function BCStatusPlayer:OnBuffStackChanged()
-- function BCStatusPlayer:OnBuffRoundAdded()
-- function BCStatusPlayer:OnDamageResistedForOther()
-- function BCStatusPlayer:OnBreaking()
-- function BCStatusPlayer:GetBreakHitInfo()

return BCStatusPlayer