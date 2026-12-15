local BCLinkingTaiJiZhenYanPlayer = class("BCLinkingTaiJiZhenYanPlayer", BattleCls.CBCLinkingPlayer)

function BCLinkingTaiJiZhenYanPlayer:Init(troopEntity, buffCmd)
    BattleCls.CBCLinkingPlayer.Init(self, troopEntity, buffCmd)

    self.fromHeight = 0
    self.toHeight = 0
end

function BCLinkingTaiJiZhenYanPlayer:CreateLinkingNode_()
    local node = BattleCls.CEffCurbChain.new()
    node:Init(self.buffEffectsInfo.chain)

    return node
end

function BCLinkingTaiJiZhenYanPlayer:ShowLinking_(fromTroopEntity, duration, autoHide, autoHideDuration, onShowed)
    self:ShowFromTerminal_()

    BattleCls.CBCLinkingPlayer.ShowLinking_(self, fromTroopEntity, duration, autoHide, autoHideDuration, onShowed)
end

function BCLinkingTaiJiZhenYanPlayer:ShowFromTerminal_()
    if not self.toTroopEntity:GetData().dead then
        local toNode = self.toTroopEntity:GetData().isSoldierTroop and self.toTroopEntity:GetDisplay() or self.toTroopEntity:GetDisplay():GetHero()
        local terminal = BattleHelper.CreateNodeByConfig(self.buffEffectsInfo.terminal, false)
        toNode:AddBoundEffectToLower(terminal, true)
        BattleHelper.PlayNodeCreatedByConfig(terminal, nil, nil, function()
            toNode:RemoveBoundEffectFromLower(terminal, true)
        end)
    end
end

return BCLinkingTaiJiZhenYanPlayer