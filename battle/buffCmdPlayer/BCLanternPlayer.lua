local BCLanternPlayer = class("BCLanternPlayer", BattleCls.CBCStatusPlayer)

function BCLanternPlayer:Play_(showText,num)
    assert(not self.played)

    self.hero = self.troopEntity:GetDisplay():GetHero()
    BattleCls.CBCStatusPlayer.Play_(self, showText)
    self.lanternNum = num
    self.lanternEffects = {}

    for i=1,self.lanternNum do
        local idx = i
        if not self.lanternStatue or  self.lanternStatue == "played" then
            self:CreateLanternNode_(i,self.buffEffectsInfo.lantern)
        elseif self.lanternStatue == "playShow" then
            self:CreateLanternNode_(i,self.buffEffectsInfo.lanternShow)
            Utils.Delay(function ( ... )
                self:CreateLanternNode_(idx,self.buffEffectsInfo.lantern)
            end,self.buffEffectsInfo.lantern.Delay)--直接配置delay里面会有提前dispose问题,带排查
        end
    end
end

function BCLanternPlayer:Dispose()
    if self.played then

        for i=1,self.lanternNum do
            self:DestroyLanternNode_(i)
        end
        self.lanternNum = 0
        self.lanternEffects = nil
        self.hero = nil
    end

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCLanternPlayer:CreateLanternNode_(idx,lanternInfo)
    local troopDisplay = self.troopEntity:GetDisplay()
    -- local lanternInfo = self.buffEffectsInfo.lantern
    local nodesUpper, nodesLower = nil,nil
    local temp = self.lanternEffects[idx] or {}
    if nil ~= lanternInfo.troop then
        local info = clone(lanternInfo.troop)
        local posInfo = lanternInfo.troopPos[idx]
        temp.troop = temp.troop or {}
        if info.upper then
            for i=1,#info.upper do
                local _config = info.upper[i]
                if _config.posInstead then
                    _config.pos = posInfo
                end
            end
        end

        if info.lower then
            for i=1,#info.lower do
                local _config = info.lower[i]
                if _config.posInstead then
                    _config.pos = posInfo
                end
            end
        end
        nodesUpper, nodesLower = troopDisplay:PlayEffectsByConfig(info, self.troopEntity:GetData().side)
        for _, effect in pairs(nodesUpper) do
            if type(effect) ~= "number" then
                effect._name_s = "CreateLanternNode_-->troop"..idx
            end
            table.insert(self.effectsOnTroop[BattleConstants.EffectLayer.UPPER], effect)
            temp.troop[#temp.troop + 1] = { ["node"] = effect , ["layer"] = BattleConstants.EffectLayer.UPPER}
        end
        for _, effect in pairs(nodesLower) do
            if type(effect) ~= "number" then
                effect._name_s = "CreateLanternNode_-->troop"..idx
            end
            table.insert(self.effectsOnTroop[BattleConstants.EffectLayer.LOWER], effect)
            temp.troop[#temp.troop + 1] = { ["node"] = effect , ["layer"] = BattleConstants.EffectLayer.LOWER}
        end
    end
    
    if nil ~= lanternInfo.hero then
        local info = clone(lanternInfo.hero)
        local posInfo = lanternInfo.heroPos[idx]
        if info.upper then
            for i=1,#info.upper do
                local _config = info.upper[i]
                if _config.posInstead then
                    _config.pos = posInfo
                end
            end
        end
        if info.lower then
            for i=1,#info.lower do
                local _config = info.lower[i]
                if _config.posInstead then
                    _config.pos = posInfo
                end
            end
        end
        temp.hero = temp.hero or {}
        nodesUpper, nodesLower = self.hero:PlayEffectsByConfig(info, self.troopEntity:GetData().side)
        for _, effect in pairs(nodesUpper) do
            table.insert(self.effectsOnHero[BattleConstants.EffectLayer.UPPER], effect)
            temp.hero[#temp.hero + 1] = { ["node"] = effect , ["layer"] = BattleConstants.EffectLayer.UPPER}
        end
        for _, effect in pairs(nodesLower) do
            table.insert(self.effectsOnHero[BattleConstants.EffectLayer.LOWER], effect)
            temp.hero[#temp.hero + 1] = { ["node"] = effect , ["layer"] = BattleConstants.EffectLayer.LOWER}
        end
    end
    self.lanternEffects[idx] = temp
end

function BCLanternPlayer:SetLanternStatue( statue )
    self.lanternStatue = statue
end
-- function BCLanternPlayer:GetPosByIndex( index )
--     return cc.p(0,0)
-- end

function BCLanternPlayer:AddLanternEffect(  )
    self.lanternNum = self.lanternNum + 1
    if not self.lanternStatue or self.lanternStatue == "played" then
        self:CreateLanternNode_(self.lanternNum,self.buffEffectsInfo.lantern)
    elseif self.lanternStatue == "playShow" then
        self:CreateLanternNode_(self.lanternNum,self.buffEffectsInfo.lanternShow)
        self:CreateLanternNode_(self.lanternNum,self.buffEffectsInfo.lantern)
    end
end

function BCLanternPlayer:RemoveEffect( layer,effect,onHero )
    local troopDisplay = self.troopEntity:GetDisplay()
    if "number" == type(effect) then
        print("RemoveEffect1")
        DelayCallMgr.CancelDelayCall(effect)
    elseif not effect.disposed then
        print("RemoveEffect2")
        if true == effect.info.bind then
            if onHero then
                self.hero:RemoveBoundEffect(layer, effect, true)
            else
                troopDisplay:RemoveBoundEffect(layer, effect, true)
            end
        else
            troopDisplay:RemoveUnBoundEffect(layer, effect, true)
        end
    else
        -- print("RemoveEffect3")
        -- print(effect)
        -- effect.:RemoveChild(effect)
    end
end

function BCLanternPlayer:DestroyLanternNode_(idx)

    local lanternEffect = self.lanternEffects[idx]
    if lanternEffect.troop then
        local _layer = nil
        for i=1,#lanternEffect.troop do
            local node = lanternEffect.troop[i].node
            for layer, effects in pairs(self.effectsOnTroop) do
                for info, _effect in pairs(effects) do
                    if node == _effect then
                        self:RemoveEffect(layer,_effect)
                        effects[info] = DelayCallMgr.DELAY_CALL_NONE
                        break
                    end
                end
            end 
            self:RemoveEffect(lanternEffect.troop[i].layer,node)
        end
    end

    if lanternEffect.hero then
        for i=1,#lanternEffect.hero do
            local node = lanternEffect.hero[i].node
            for layer, effects in pairs(self.effectsOnHero) do
                for info, _effect in pairs(effects) do
                    if node == _effect then
                        self:RemoveEffect(layer,_effect,true)
                        effects[info] = DelayCallMgr.DELAY_CALL_NONE
                        break
                    end
                end
            end
            self:RemoveEffect(lanternEffect.troop[i].layer,node,true)
        end
    end
    -- for layer, effects in pairs(self.effectsOnHero) do
    --     for info, effect in pairs(effects) do
    --         if "number" == type(effect) then
    --             DelayCallMgr.CancelDelayCall(effect)
    --         elseif not effect.disposed then
    --             if true == effect.info.bind then
    --                 troopDisplay:GetHero():RemoveBoundEffect(layer, effect, true)
    --             else
    --                 troopDisplay:RemoveUnBoundEffect(layer, effect, true)
    --             end
    --         end
    --     end
    -- end
    self.lanternEffects[idx] = nil
end

function BCLanternPlayer:RemoveLanternEffect( )
    self:DestroyLanternNode_(self.lanternNum)
    self.lanternNum = self.lanternNum - 1
end


function BCLanternPlayer:FadeOut_(duration, callback)
    -- self.maskFront:FadeOut(duration)
    -- self.maskBack:FadeOut(duration)
    print("BCLanternPlayer:FadeOut_")
    BattleCls.CBCStatusPlayer.FadeOut_(self, duration, callback)
end

return BCLanternPlayer