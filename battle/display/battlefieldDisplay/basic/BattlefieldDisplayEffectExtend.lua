local BattlefieldDisplayEffectExtend = class("BattlefieldDisplayEffectExtend")

local _tableInsert
local _tableRemove
local _tableIndexOf

function BattlefieldDisplayEffectExtend:Init(autoCreateAndDisposeLayers)
    _tableInsert = table.insert
    _tableRemove = table.remove
    _tableIndexOf = table.indexof

    self.layerLower = nil
    self.layerUpper = nil

    self.effectsBoundInSky = {}
    self.effectsBoundOnGround = {}

    self.effectsUnBoundOnUpper = {}
    self.effectsUnBoundOnLower = {}
    self.autoCreateAndDisposeLayers = true
    if false == autoCreateAndDisposeLayers then
        self:SetAutoCreateAndDisposeLayers(false)
    end
end

function BattlefieldDisplayEffectExtend:SetAutoCreateAndDisposeLayers(auto)
    if auto == self.autoCreateAndDisposeLayers then return end

    self.autoCreateAndDisposeLayers = auto

    if not self.autoCreateAndDisposeLayers then
        if nil == self.layerLower then
            self:CreateLowerLayer_()
        end
        if nil == self.layerUpper then
            self:CreateUpperLayer_()
        end

    else
        if 0 == self.layerLower:GetChildNum() then
            self:DisposeLowerLayer_()
        end
        if 0 == self.layerUpper:GetChildNum() then
            self:DisposeUpperLayer_()
        end
    end
end

function BattlefieldDisplayEffectExtend:CreateLowerLayer_()
    self.layerLower = BattleCls.CBattlefieldDisplay.new()
    self.layerLower:Init(nil, "lower")
    self:AddChildAt(self.layerLower, 0)
    self.layerLower.nodeBattlefield.bottomWhenSorted = true

    self.layerLower.UpdateChildren_ = function(_, delta)
        local childrenToSort = {}
        for _, child in pairs(self.layerLower.children) do
            if (not (child.isContainer and nil == next(child.children))) and (child.isVisible) then
                child:Update(delta)
                if child.needToBeSortedByParent then
                    if not _tableIndexOf(self.effectsBoundOnGround, child) then
                        _tableInsert(childrenToSort, child.nodeBattlefield)
                        child.needToBeSortedByParent = false
                    end
                end
            end
        end

        return childrenToSort
    end
end

function BattlefieldDisplayEffectExtend:CreateUpperLayer_()
    self.layerUpper = BattleCls.CBattlefieldDisplay.new()
    self.layerUpper:Init(nil, "upper")
    self:AddChild(self.layerUpper)
    self.layerUpper.nodeBattlefield.topWhenSorted = true

    self.layerUpper.UpdateChildren_ = function(_, delta)
        local childrenToSort = {}
        for _, child in pairs(self.layerUpper.children) do
            if (not (child.isContainer and nil == next(child.children))) and (child.isVisible) then
                child:Update(delta)
                if child.needToBeSortedByParent then
                    if not _tableIndexOf(self.effectsBoundInSky, child) then
                        _tableInsert(childrenToSort, child.nodeBattlefield)
                        child.needToBeSortedByParent = false
                    end
                end
            end

        end

        return childrenToSort
    end
end

function BattlefieldDisplayEffectExtend:DisposeLowerLayer_()
    self.layerLower:Dispose()
    self.layerLower = nil
end

function BattlefieldDisplayEffectExtend:DisposeUpperLayer_()
    self.layerUpper:Dispose()
    self.layerUpper = nil
end

function BattlefieldDisplayEffectExtend:Dispose()
    for _, effect in pairs(self.effectsBoundInSky) do
        BattleStage.RemoveNodeFromSky(effect, true)
    end
    self.effectsBoundInSky = nil
    for _, effect in pairs(self.effectsBoundOnGround) do
        BattleStage.RemoveNodeFromGround(effect, true)
    end
    self.effectsBoundOnGround = nil

    self.effectsUnBoundOnUpper = nil
    self.effectsUnBoundOnLower = nil

    if self.layerLower then
        self:DisposeLowerLayer_()
    end
    if self.layerUpper then
        self:DisposeUpperLayer_()
    end
end

function BattlefieldDisplayEffectExtend:Update(delta)
    local effectsToUpdate = {}

    if self.posUpdated then
        for effect, posInfo in pairs(self.effectsUnBoundOnLower) do
            effect:SetWorldPosSandbox(posInfo[1])
            effectsToUpdate[effect] = true
        end
        for effect, posInfo in pairs(self.effectsUnBoundOnUpper) do
            effect:SetWorldPosSandbox(posInfo[1])
            effectsToUpdate[effect] = true
        end
    end
    
    if self.heightUpdated then
        for effect, posInfo in pairs(self.effectsUnBoundOnLower) do
            effect:SetWorldHeight(posInfo[2])
            effectsToUpdate[effect] = true
        end
        for effect, posInfo in pairs(self.effectsUnBoundOnUpper) do
            effect:SetWorldHeight(posInfo[2])
            effectsToUpdate[effect] = true
        end
    end

    for effect, _ in pairs(effectsToUpdate) do
        effect:Update(0)
    end

    local selfColor, effectColor
    for _, effect in pairs(self.effectsBoundInSky) do
        if effect.isVisible and (self.colorUpdated or effect.colorUpdated or self.alphaUpdated or effect.alphaUpdated) then
            if nil == selfColor then selfColor = self.nodeBattlefield:GetLocalColor() end
            effectColor = effect.nodeBattlefield:GetLocalColor()
            
            effect.nodeBattlefield:SetLocalColor(cc.c4b(selfColor.r + effectColor.r, selfColor.g + effectColor.g, selfColor.b + effectColor.b, selfColor.a * effectColor.a / 255))
        end
    end
    for _, effect in pairs(self.effectsBoundOnGround) do
        if effect.isVisible and (self.colorUpdated or effect.colorUpdated or self.alphaUpdated or effect.alphaUpdated) then
            if nil == selfColor then selfColor = self.nodeBattlefield:GetLocalColor() end
            effectColor = effect.nodeBattlefield:GetLocalColor()
            
            effect.nodeBattlefield:SetLocalColor(cc.c4b(selfColor.r + effectColor.r, selfColor.g + effectColor.g, selfColor.b + effectColor.b, selfColor.a * effectColor.a / 255))
        end
    end
end

-----------------------------------------------------------------

function BattlefieldDisplayEffectExtend:Show()
    for _, effect in pairs(self.effectsBoundOnGround) do
        effect:GetNodeBattlefield():Show()
    end
    for _, effect in pairs(self.effectsBoundInSky) do
        effect:GetNodeBattlefield():Show()
    end
end

function BattlefieldDisplayEffectExtend:Hide()
    for _, effect in pairs(self.effectsBoundOnGround) do
        effect:GetNodeBattlefield():Hide()
    end
    for _, effect in pairs(self.effectsBoundInSky) do
        effect:GetNodeBattlefield():Hide()
    end
end

function BattlefieldDisplayEffectExtend:DarkenByModal(darkValue, duration)
    for _, effect in pairs(self.effectsBoundInSky) do
        effect:DarkenByModal(darkValue, duration)
    end
    for _, effect in pairs(self.effectsBoundOnGround) do
        effect:DarkenByModal(darkValue, duration)
    end
end

function BattlefieldDisplayEffectExtend:LightByModal(duration)
    for _, effect in pairs(self.effectsBoundInSky) do
        effect:LightByModal(duration)
    end
    for _, effect in pairs(self.effectsBoundOnGround) do
        effect:LightByModal(duration)
    end
end

function BattlefieldDisplayEffectExtend:FadeIn(duration)
    for _, effect in pairs(self.effectsBoundInSky) do
        effect:FadeIn(duration)
    end
    for _, effect in pairs(self.effectsBoundOnGround) do
        effect:FadeIn(duration)
    end
end

function BattlefieldDisplayEffectExtend:FadeOut(duration)
    for _, effect in pairs(self.effectsBoundInSky) do
        effect:FadeOut(duration)
    end
    for _, effect in pairs(self.effectsBoundOnGround) do
        effect:FadeOut(duration)
    end
end

-----------------------------------------------------------------

function BattlefieldDisplayEffectExtend:AddBoundEffect(layer, effect, toEniv)
    if BattleConstants.EffectLayer.UPPER == layer then
        self:AddBoundEffectToUpper(effect, toEniv)
    elseif BattleConstants.EffectLayer.LOWER == layer then
        self:AddBoundEffectToLower(effect, toEniv)
    end
end

function BattlefieldDisplayEffectExtend:RemoveBoundEffect(layer, effect, autoDispose)
    if BattleConstants.EffectLayer.UPPER == layer then
        self:RemoveBoundEffectFromUpper(effect, autoDispose)
    elseif BattleConstants.EffectLayer.LOWER == layer then
        self:RemoveBoundEffectFromLower(effect, autoDispose)
    end
end

function BattlefieldDisplayEffectExtend:AddUnBoundEffect(layer, effect, toEniv)
    if BattleConstants.EffectLayer.UPPER == layer then
        self:AddUnBoundEffectToUpper(effect, toEniv)
    elseif BattleConstants.EffectLayer.LOWER == layer then
        self:AddUnBoundEffectToLower(effect, toEniv)
    end
end

function BattlefieldDisplayEffectExtend:RemoveUnBoundEffect(layer, effect, autoDispose)
    if BattleConstants.EffectLayer.UPPER == layer then
        self:RemoveUnBoundEffectFromUpper(effect, autoDispose)
    elseif BattleConstants.EffectLayer.LOWER == layer then
        self:RemoveUnBoundEffectFromLower(effect, autoDispose)
    end
end

-- the effect will move with me
-----------------------------------------------------------------

function BattlefieldDisplayEffectExtend:AddBoundEffectToUpper(effect, toSky)
    if nil == self.layerUpper then
        self:CreateUpperLayer_()
    end

    self.layerUpper:AddChild(effect)

    if true == toSky then
        BattleStage.AddNodeToSky(effect, false)
        if false == _tableIndexOf(self.effectsBoundInSky, effect) then
            _tableInsert(self.effectsBoundInSky, effect)
        end

        if self:IsVisible() then
            effect:GetNodeBattlefield():Show()
        else
            effect:GetNodeBattlefield():Hide()
        end
    end
end

function BattlefieldDisplayEffectExtend:RemoveBoundEffectFromUpper(effect, autoDispose)
    if nil == autoDispose then autoDispose = true end

    local idx = _tableIndexOf(self.effectsBoundInSky, effect)

    if false ~= idx then
        _tableRemove(self.effectsBoundInSky, idx)
        self.layerUpper:RemoveChild(effect)
        BattleStage.RemoveNodeFromSky(effect, autoDispose)
        if 0 == self.layerUpper:GetChildNum() then
            self:DisposeUpperLayer_()
        end

    else
        effect:LeaveParent()
        if false ~= autoDispose then
            effect:Dispose()
        end
    end
end

function BattlefieldDisplayEffectExtend:AddBoundEffectToLower(effect, toGround)
    if nil == self.layerLower then
        self:CreateLowerLayer_()
    end

    self.layerLower:AddChild(effect)

    if true == toGround then
        BattleStage.AddNodeToGround(effect, false)
        if false == _tableIndexOf(self.effectsBoundOnGround, effect) then
            _tableInsert(self.effectsBoundOnGround, effect)
        end

        if self:IsVisible() then
            effect:GetNodeBattlefield():Show()
        else
            effect:GetNodeBattlefield():Hide()
        end
    end
end

function BattlefieldDisplayEffectExtend:RemoveBoundEffectFromLower(effect, autoDispose)
    if nil == autoDispose then autoDispose = true end

    local idx = _tableIndexOf(self.effectsBoundOnGround, effect)

    if false ~= idx then
        _tableRemove(self.effectsBoundOnGround, idx)
        self.layerLower:RemoveChild(effect)
        BattleStage.RemoveNodeFromGround(effect, autoDispose)
        if 0 == self.layerLower:GetChildNum() then
            self:DisposeLowerLayer_()
        end
    
    else
        effect:LeaveParent()
        if false ~= autoDispose then
            effect:Dispose()
        end
    end
end

-- the effect will not move with me
-----------------------------------------------------------------

function BattlefieldDisplayEffectExtend:AddUnBoundEffectToUpper(effect, toSky)
    if true == toSky then
        effect:SetPosSandbox(cc.pAdd(self:GetWorldPosSandbox(), effect:GetPosSandbox()))
        effect:SetScaleSandbox(cc.p(self:GetWorldScaleSandbox().x * effect:GetScaleSandbox().x, self:GetWorldScaleSandbox().y * effect:GetScaleSandbox().y))
        effect:SetHeight(effect:GetHeight() + self:GetWorldHeight())
        BattleStage.AddNodeToSky(effect, true)
    
    else
        if nil == self.layerUpper then
            self:CreateUpperLayer_()
        end
        self.layerUpper:AddChild(effect)
        self.effectsUnBoundOnUpper[effect] = {effect:GetWorldPosSandbox(), effect:GetWorldHeight()}
    end
end

function BattlefieldDisplayEffectExtend:RemoveUnBoundEffectFromUpper(effect, autoDispose)
    if nil == autoDispose then autoDispose = true end

    local idx = false
    if not self.disposed then
        idx = _tableIndexOf(table.keys(self.effectsUnBoundOnUpper), effect)
    end

    if false ~= idx then
        self.layerUpper:RemoveChild(effect)
        self.effectsUnBoundOnUpper[effect] = nil

        if false ~= autoDispose then
            effect:Dispose()
        end
    else
        BattleStage.RemoveNodeFromSky(effect, autoDispose)
    end
end

function BattlefieldDisplayEffectExtend:AddUnBoundEffectToLower(effect, toGround)
    if true == toGround then
        effect:SetPosSandbox(cc.pAdd(self:GetWorldPosSandbox(), effect:GetPosSandbox()))
        effect:SetScaleSandbox(cc.p(self:GetWorldScaleSandbox().x * effect:GetScaleSandbox().x, self:GetWorldScaleSandbox().y * effect:GetScaleSandbox().y))

        BattleStage.AddNodeToGround(effect, true)
    
    else
        if nil == self.layerLower then
            self:CreateLowerLayer_()
        end

        self.layerLower:AddChild(effect)
        self.effectsUnBoundOnLower[effect] = {effect:GetWorldPosSandbox(), effect:GetWorldHeight()}
    end
end

function BattlefieldDisplayEffectExtend:RemoveUnBoundEffectFromLower(effect, autoDispose)
    if nil == autoDispose then autoDispose = true end

    local idx = false
    if not self.disposed then
        idx = _tableIndexOf(table.keys(self.effectsUnBoundOnLower), effect)
    end

    if false ~= idx then
        self.layerLower:RemoveChild(effect)
        self.effectsUnBoundOnLower[effect] = nil

        if true == autoDispose then
            effect:Dispose()
        end
    else
        BattleStage.RemoveNodeFromGround(effect, autoDispose)
    end
end

-----------------------------------------------------------------

function BattlefieldDisplayEffectExtend:PlayEffectsByConfig(config, side, targetLoc--[[loc to replace "target" in move info]], onInfoEventFunc, onInfoEventFuncParams, callback)
    local nodesUpper = {}
    local nodesLower = {}

    local effectNum = 0
    local effectFinishedNum = 0
    
    local function OnEffectPlayFinished(node, layer, boundToMe)
        effectFinishedNum = effectFinishedNum + 1
        if BattleConstants.EffectLayer.UPPER == layer then
            if true == boundToMe then
                self:RemoveBoundEffectFromUpper(node, true)
            else
                self:RemoveUnBoundEffectFromUpper(node, true)
            end

        elseif BattleConstants.EffectLayer.LOWER == layer then
            if true == boundToMe then 
                self:RemoveBoundEffectFromLower(node, true)
            else
                self:RemoveUnBoundEffectFromLower(node, true)
            end
        end
    
        if effectFinishedNum == effectNum then
            if nil ~= callback then callback() end
        end
    end
   
    if nil ~= config.upper then
        for _, effectInfo in pairs(config.upper) do
            if nil == effectInfo.side or side == effectInfo.side then
                local node = BattleHelper.CreateNodeByConfig(effectInfo, false, side, targetLoc)
                nodesUpper[effectInfo.name or effectInfo] = node
                local function Play()
                    if self.disposed then return end

                    -- local node = BattleHelper.CreateNodeByConfig(effectInfo, false, side, targetLoc)

                    if nil == effectInfo.bind then effectInfo.bind = false end
                    if nil == effectInfo.toEnvi then effectInfo.toEnvi = true end

                    if true == effectInfo.bind then
                        self:AddBoundEffectToUpper(node, effectInfo.toEnvi)
                    else
                        self:AddUnBoundEffectToUpper(node, effectInfo.toEnvi)
                    end

                    -- nodesUpper[effectInfo.name or effectInfo] = node

                    BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, onInfoEventFuncParams, OnEffectPlayFinished, BattleConstants.EffectLayer.UPPER, effectInfo.bind)
                end

                effectNum = effectNum + 1
                if effectInfo.delay and effectInfo.delay > 0 then
                    -- nodesUpper[effectInfo.name or effectInfo] = DelayCallMgr.DelayCall(Play, effectInfo.delay)
                    DelayCallMgr.DelayCall(Play, effectInfo.delay)
                else
                    Play()
                end
            end
        end
    end

    if nil ~= config.lower then
        for _, effectInfo in pairs(config.lower) do
            if nil == effectInfo.side or side == effectInfo.side then
                local node = BattleHelper.CreateNodeByConfig(effectInfo, false, side, targetLoc)
                nodesLower[effectInfo.name or effectInfo] = node
                local function Play()
                    if self.disposed then return end

                    -- local node = BattleHelper.CreateNodeByConfig(effectInfo, false, side, targetLoc)

                    if nil == effectInfo.toEnvi then effectInfo.toEnvi = true end
                    if nil == effectInfo.bind then effectInfo.bind = false end

                    if true == effectInfo.bind then
                        self:AddBoundEffectToLower(node, effectInfo.toEnvi)
                    else
                        self:AddUnBoundEffectToLower(node, effectInfo.toEnvi)
                    end
                
                    -- nodesLower[effectInfo.name or effectInfo] = node
                    
                    BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, onInfoEventFuncParams, OnEffectPlayFinished, BattleConstants.EffectLayer.LOWER, effectInfo.bind)
                end

                effectNum = effectNum + 1
                if effectInfo.delay and effectInfo.delay > 0 then
                    -- nodesLower[effectInfo.name or effectInfo] = DelayCallMgr.DelayCall(Play, effectInfo.delay)
                    DelayCallMgr.DelayCall(Play, effectInfo.delay)
                else
                    Play()
                end
            end
        end
    end

    if nil ~= config.operations then
        BattleHelper.RunOperationsByConfig(self, config.operations)
    end
    
    if 0 == effectNum then
        if nil ~= callback then callback() end
    end

    return nodesUpper, nodesLower
end

return BattlefieldDisplayEffectExtend