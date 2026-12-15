local BuffCmdAbstractPlayer = class("BuffCmdAbstractPlayer")

function BuffCmdAbstractPlayer:Init(troopEntity, buffCmd)
    self.troopEntity = troopEntity
    self.buffCmd = buffCmd

    self.buffCmd.player = self

    if BattleConstants.BuffCmdType.STATUS == self.buffCmd.type then
        self.buffEffectsInfo = BuffEffectTable.buff[self.buffCmd.status] or {}
    elseif BattleConstants.BuffCmdType.ATTR == self.buffCmd.type then
        self.buffEffectsInfo = BuffEffectTable.buff[self.buffCmd.attr] or {}
    elseif BattleConstants.BuffCmdType.LINKING == self.buffCmd.type then
        self.buffEffectsInfo = BuffEffectTable.buff[self.buffCmd.linking] or {}
    end

    if nil ~= self.buffEffectsInfo[buffCmd.buff.id] then
        self.buffEffectsInfo = self.buffEffectsInfo[buffCmd.buff.id]
    end

    if self.troopEntity:GetData().isSoldierTroop then
        self.buffEffectsInfo = table.deepCopy(self.buffEffectsInfo)
        if nil ~= self.buffEffectsInfo.hero then
            if nil == self.buffEffectsInfo.troop then
                self.buffEffectsInfo.troop = {}
            end
            if nil ~= self.buffEffectsInfo.hero.upper then
                if nil == self.buffEffectsInfo.troop.upper then
                    self.buffEffectsInfo.troop.upper = {}
                end
                for _, effect in pairs(self.buffEffectsInfo.hero.upper) do
                    table.insert(self.buffEffectsInfo.troop.upper, effect)
                end
            end
            if nil ~= self.buffEffectsInfo.hero.lower then
                if nil == self.buffEffectsInfo.troop.lower then
                    self.buffEffectsInfo.troop.lower = {}
                end
                for _, effect in pairs(self.buffEffectsInfo.hero.lower) do
                    table.insert(self.buffEffectsInfo.troop.lower, effect)
                end
            end
            self.buffEffectsInfo.hero = nil
        end
    end

    self.effectsOnTroop = {}
    self.effectsOnTroop[BattleConstants.EffectLayer.UPPER] = {}
    self.effectsOnTroop[BattleConstants.EffectLayer.LOWER] = {}
    
    self.effectsOnHero = {}
    self.effectsOnHero[BattleConstants.EffectLayer.UPPER] = {}
    self.effectsOnHero[BattleConstants.EffectLayer.LOWER] = {}

    self.played = false

    self.resReady = false
    self.onResReadyFunc = nil
    self.playArgsWhenWaitingResReady = nil
    BattleEffectResLoader.PreloadByEffectConfig(self.buffEffectsInfo, function()
        self.resReady = true

        if self.playArgsWhenWaitingResReady then
            if self.onResReadyFunc then
                self.onResReadyFunc()
                self.onResReadyFunc = nil
            end

            self:Play_(unpack(self.playArgsWhenWaitingResReady))
            self.playArgsWhenWaitingResReady = nil
        end
    end)
end

function BuffCmdAbstractPlayer:WaitResReadyThenPlay(onResReadyFunc, ...)
    if self.resReady then
        if nil ~= onResReadyFunc then onResReadyFunc() end
        self:Play_(...)
    
    else
        self.onResReadyFunc = onResReadyFunc
        self.playArgsWhenWaitingResReady = {...}
    end
end

function BuffCmdAbstractPlayer:AddListeners_()
end

function BuffCmdAbstractPlayer:RemoveListeners_()
end

function BuffCmdAbstractPlayer:Play_(callback)
    assert(not self.played)

    local troopDisplay = self.troopEntity:GetDisplay()
    
    local nodesUpper, nodesLower
    
    if nil ~= self.buffEffectsInfo.troop then
        nodesUpper, nodesLower = troopDisplay:PlayEffectsByConfig(self.buffEffectsInfo.troop, self.troopEntity:GetData().side)
        for _, effect in pairs(nodesUpper) do
            table.insert(self.effectsOnTroop[BattleConstants.EffectLayer.UPPER], effect)
        end
        for _, effect in pairs(nodesLower) do
            table.insert(self.effectsOnTroop[BattleConstants.EffectLayer.LOWER], effect)
        end
    end
    
    if nil ~= self.buffEffectsInfo.hero then
        nodesUpper, nodesLower = troopDisplay:GetHero():PlayEffectsByConfig(self.buffEffectsInfo.hero, self.troopEntity:GetData().side)
        for _, effect in pairs(nodesUpper) do
            table.insert(self.effectsOnHero[BattleConstants.EffectLayer.UPPER], effect)
        end
        for _, effect in pairs(nodesLower) do
            table.insert(self.effectsOnHero[BattleConstants.EffectLayer.LOWER], effect)
        end
    end

    self:AddListeners_()
    
    self.played = true
end

function BuffCmdAbstractPlayer:FadeOut_(duration, callback)
    for layer, effects in pairs(self.effectsOnTroop) do
        for info, effect in pairs(effects) do
            if "number" ~= type(effect) and not effect.disposed then
                effect:FadeOut(duration)
            else
                DelayCallMgr.CancelDelayCall(effect)
                effects[info] = DelayCallMgr.DELAY_CALL_NONE
            end
        end
    end
    
    for layer, effects in pairs(self.effectsOnHero) do
        for info, effect in pairs(effects) do
            if "number" ~= type(effect) and not effect.disposed then 
                effect:FadeOut(duration)
            else
                DelayCallMgr.CancelDelayCall(effect)
                effects[info] = DelayCallMgr.DELAY_CALL_NONE
            end
        end
    end

    if nil ~= callback then
        DelayCallMgr.DelayCall(callback, duration)
    end
end

function BuffCmdAbstractPlayer:HideAndDispose(fadeOutDuration, callback)
    local function OnFadedOut()
        self:Dispose()
        if nil ~= callback then callback() end
    end
    
    if not self.resReady or 0 == fadeOutDuration then
        OnFadedOut()
    else
        self:RemoveListeners_()
        self:FadeOut_(fadeOutDuration, OnFadedOut)
    end
end

function BuffCmdAbstractPlayer:Dispose()
    self:RemoveListeners_()

    local troopDisplay = self.troopEntity:GetDisplay()

    for layer, effects in pairs(self.effectsOnTroop) do
        for info, effect in pairs(effects) do
            if "number" == type(effect) then
                DelayCallMgr.CancelDelayCall(effect)
            elseif not effect.disposed then
                if true == effect.info.bind then
                    troopDisplay:RemoveBoundEffect(layer, effect, true)
                else
                    troopDisplay:RemoveUnBoundEffect(layer, effect, true)
                end
            end
        end
    end
    
    for layer, effects in pairs(self.effectsOnHero) do
        for info, effect in pairs(effects) do
            if "number" == type(effect) then
                DelayCallMgr.CancelDelayCall(effect)
            elseif not effect.disposed then
                if true == effect.info.bind then
                    troopDisplay:GetHero():RemoveBoundEffect(layer, effect, true)
                else
                    troopDisplay:RemoveUnBoundEffect(layer, effect, true)
                end
            end
        end
    end

    self.effectsOnTroop = nil
    self.effectsOnHero = nil

    self.onResReadyFunc = nil
    self.playArgsWhenWaitingResReady = nil
    BattleEffectResLoader.FreeByEffectConfig(self.buffEffectsInfo)
    self.resReady = nil

    self.buffEffectsInfo = nil

    self.played = nil

    self.buffCmd.player = nil
    self.buffCmd = nil

    self.troopEntity = nil
end

function BuffCmdAbstractPlayer:Update(delta)
end

return BuffCmdAbstractPlayer