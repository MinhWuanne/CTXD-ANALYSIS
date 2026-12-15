local BCAttrPlayer = class("BCAttrPlayer", BattleCls.CBuffCmdAbstractPlayer)

function BCAttrPlayer:Play_(callback)
    assert(not self.played)

    local troopDisplay = self.troopEntity:GetDisplay()

    if not BuffEffectTable.buff[self.buffCmd.attr].invisible then
        local showTextNodeOnHero = troopDisplay.showTextNodeOnHero
        troopDisplay.showTextNodeOnHero = true
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.BUFF_ATTR)
        textNode:Show(troopDisplay:GetShowTextPos(), self.buffCmd.attr, 2, troopDisplay:GetShowTextOwner())
        troopDisplay.showTextNodeOnHero = showTextNodeOnHero
    end

    local funcs = {}
    local funcChain = FuncChainMgr.GetFuncChain()
    
    if nil ~= self.buffEffectsInfo.troop then
        table.insert(funcs, {function(callback)
            local nodesUpper, nodesLower = troopDisplay:PlayEffectsByConfig(self.buffEffectsInfo.troop, self.troopEntity:GetData().side, BattleConstants.TROOP_LOC_NONE, nil, nil, callback)
            for _, effect in pairs(nodesUpper) do
                table.insert(self.effectsOnTroop[BattleConstants.EffectLayer.UPPER], effect)
            end
            for _, effect in pairs(nodesLower) do
                table.insert(self.effectsOnTroop[BattleConstants.EffectLayer.LOWER], effect)
            end
        end})
    end
    
    if nil ~= self.buffEffectsInfo.hero then
        if not troopDisplay:GetHero().dead then
            table.insert(funcs, {function(callback)
                local nodesUpper, nodesLower = troopDisplay:GetHero():PlayEffectsByConfig(self.buffEffectsInfo.hero, self.troopEntity:GetData().side, BattleConstants.TROOP_LOC_NONE, nil, nil, callback)
                for _, effect in pairs(nodesUpper) do
                    table.insert(self.effectsOnHero[BattleConstants.EffectLayer.UPPER], effect)
                end
                for _, effect in pairs(nodesLower) do
                    table.insert(self.effectsOnHero[BattleConstants.EffectLayer.LOWER], effect)
                end
            end})
        end
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
    
    self.played = true
end

return BCAttrPlayer