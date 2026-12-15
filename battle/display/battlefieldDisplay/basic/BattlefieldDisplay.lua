local BattlefieldDisplay = class("BattlefieldDisplay")

local _CalcPosPerspective
local _CalcScalePerspective
local _PosPerspectiveToRoot
local _ScaleBattlefieldToRoot
local _PosPerspectiveToScreen

local _mathAbs
local _mathRandom

local _tableInsert
local _tableRemove
local _tableIndexOf

function BattlefieldDisplay:Init(nodeBattlefield, name)
    _CalcPosPerspective = BattleStage.CalcPosPerspective
    _CalcScalePerspective = BattleStage.CalcScalePerspective
    _PosPerspectiveToRoot = BattleStage.PosPerspectiveToRoot
    _ScaleBattlefieldToRoot = BattleStage.ScaleBattlefieldToRoot
    _PosPerspectiveToScreen = BattleStage.PosPerspectiveToScreen

    _mathAbs = math.abs
    _mathRandom = math.random

    _tableInsert = table.insert
    _tableRemove = table.remove
    _tableIndexOf = table.indexof

    self.nodeBattlefield = nodeBattlefield or BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.NODE)
    self.nodeBattlefield:SetUpdateForce(true)

    self.nodeBattlefield.owner = self

    self.isContainer = (nil == nodeBattlefield)
    -- self.nodeBattlefield:SetCreateRenderLayer(self.isContainer)
    self.scalePerspectiveEnabled = not self.isContainer
    self.scaleInheritParent = true

    self.nodeSandbox = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.NODE)
    self.nodeSandbox:FormatWorldInfo()
    
    self:SetName(name or "")

    self.parent = nil
    self.children = {}

    self.actions = {}
    self.actionTypes = {}
    self.actionTypes[BattleConstants.WolfActionType.POS] = 0
    self.actionTypes[BattleConstants.WolfActionType.SCALE] = 0
    self.actionTypes[BattleConstants.WolfActionType.COLOR] = 0
    self.actionTypes[BattleConstants.WolfActionType.ALPHA] = 0

    self.worldPosPerspectiveWithoutHeight = cc.p(0, 0)
    self.worldHeightPerspective = 0
    self.worldScalePerspective = cc.p(1, 1)
    self.localScaleSandbox = cc.p(1, 1)
    self.worldScaleSandbox = cc.p(1, 1)

    self.nodeBattlefield.topWhenSorted = false
    self.nodeBattlefield.bottomWhenSorted = false
    self.nodeBattlefield.sortPos = self.worldPosPerspectiveWithoutHeight
    self.nodeBattlefield.sortLevel = 0  --nodes with smaller sortLevel cover

    self.localHeight = 0

    self.posChanged = true
    self.heightChanged = true

    self.scaleChanged = true
    self.scaleUpdatedPosY = 99999
    self:GenNextUpdateScalePosYThreshold_()

    self.alphaChanged = true
    self.colorChanged = true

    self.autoSortChildren = false
    self.needToBeSortedByParent = true

    self.fadeAction = nil
    self.moveAction = nil
    self.moveInfo = {}
    self.changeShaderInfo = nil
    self.changeHeightInfo = nil

    self.darkValue = 0
    self.darkenLightInfo = nil

    self.updateTimerKeeping = false
    self.updateTimer = 1
    self.onBattleRatioChangedFunc = nil

    self.posUpdated = false
    self.heightUpdated = false
    self.scaleUpdated = false
    self.alphaUpdated = false
    self.colorUpdated = false

    self.reCalcTransformNeeded = false

    self.isVisible = true

    self.disposed = false
end

function BattlefieldDisplay:Dispose()
    if self.disposed then return end

    self:LeaveParent()
    self.parent = nil

    for _, child in pairs(table.copy(self.children)) do
        child:Dispose()
    end
    self.children = nil

    self:StopMoveInSandbox(true)
    self.moveInfo = nil

    self:StopFade(true)

    self:StopAllActions()
    self.actions = nil
    self.actionTypes = nil
    
    self:StopChangeHeight(true)

    self:StopChangeShader(true)

    self.nodeBattlefield.topWhenSorted = nil
    self.nodeBattlefield.bottomWhenSorted = nil
    self.nodeBattlefield.sortPos = nil
    self.nodeBattlefield.sortLevel = nil

    self.worldPosPerspectiveWithoutHeight = nil
    self.worldHeightPerspective = nil
    self.worldScalePerspective = nil
    self.localScaleSandbox = nil
    self.worldScaleSandbox = nil

    self.localHeight = 0

    self.darkValue = nil
    self.darkenLightInfo = nil

    self.updateTimerKeeping = nil
    self.updateTimer = nil
    if nil ~= self.onBattleRatioChangedFunc then
        BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, self.onBattleRatioChangedFunc)            
        self.onBattleRatioChangedFunc = nil
    end
    
    BattleMgrCur.GetWolfNodePool():RecycleNode(self.nodeBattlefield)
    self.nodeBattlefield = nil

    BattleMgrCur.GetWolfNodePool():RecycleNode(self.nodeSandbox)
    self.nodeSandbox = nil

    self.posChanged = nil
    self.heightChanged = nil
    self.scaleChanged = nil
    self.alphaChanged = nil
    self.colorChanged = nil

    self.posUpdated = nil
    self.heightUpdated = nil
    self.scaleUpdated = nil
    self.alphaUpdated = nil
    self.colorUpdated = nil

    self.reCalcTransformNeeded = nil

    self.autoSortChildren = nil
    self.needToBeSortedByParent = nil

    self.name = nil

    self.isVisible = nil

    self.disposed = true
end

function BattlefieldDisplay:SetName(name)
    self.name = name or ""
    self.nodeSandbox:SetNodeName(self.name)
    self.nodeBattlefield:SetNodeName(self.name)
end

function BattlefieldDisplay:SetSortLevel(level)
    self.nodeBattlefield.sortLevel = level
end

function BattlefieldDisplay:Show()
    if self.isVisible then return end

    self.nodeBattlefield:Show()
    self.isVisible = true

    self:Refresh()
end

function BattlefieldDisplay:Hide()
    if not self.isVisible then return end

    self.nodeBattlefield:Hide()
    self.isVisible = false
end

function BattlefieldDisplay:IsVisible()
    return self.isVisible
end

function BattlefieldDisplay:GetChildByName(name)
    for _, child in pairs(self.children) do
        if child.name == name then
            return child
        end
    end
    return nil
end

function BattlefieldDisplay:GetParent()
    return self.parent
end

-------------------------------------------------------------

function BattlefieldDisplay:GetNodeBattlefield()
    return self.nodeBattlefield
end

function BattlefieldDisplay:GetNodeSandbox()
    return self.nodeSandbox
end

-------------------------------------------------------------

function BattlefieldDisplay:GetPosSandbox()
    return self.nodeSandbox:GetLocalPos()
end

function BattlefieldDisplay:SetPosSandbox(pos)
    self.nodeSandbox:SetLocalPos(pos)
    self.posChanged = true
end

function BattlefieldDisplay:GetHeight()
    return self.localHeight
end

function BattlefieldDisplay:SetHeight(height)
    self.localHeight = height
    self.heightChanged = true
end

function BattlefieldDisplay:GetPosSandboxWithHeight()
    return self.nodeSandbox:GetLocalPos(), self.localHeight
end

function BattlefieldDisplay:SetPosSandboxWithHeight(pos, height)
    if nil ~= pos then
        self:SetPosSandbox(pos)
    end
    if nil ~= height then
        self:SetHeight(height)
    end
end

function BattlefieldDisplay:GetWorldPosSandbox(deltaPosSandbox)
    if nil == deltaPosSandbox then
        deltaPosSandbox = cc.p(0, 0)
    end

    return self.nodeSandbox:PosLocal2World(deltaPosSandbox)
end

function BattlefieldDisplay:SetWorldPosSandbox(pos)
    self.nodeSandbox:SetWorldPos(pos)
    self.posChanged = true
end

function BattlefieldDisplay:GetWorldHeight()
    if nil == self.parent then
        return self.localHeight
    elseif 0 == self.localHeight then
        return self.parent:GetWorldHeight()
    else
        return self.parent:GetWorldHeight() + self.localHeight * self.parent.nodeSandbox:GetLocalScale().x
    end
end

function BattlefieldDisplay:SetWorldHeight(height)
    if nil == self.parent then
        self.localHeight = height
    else
        self.localHeight = height - self.parent:GetWorldHeight()
    end
end

function BattlefieldDisplay:PosSandboxWorld2Local(pos)
    return self.nodeSandbox:PosWorld2Local(pos)
end

function BattlefieldDisplay:PosSandboxLocal2World(pos)
    return self.nodeSandbox:PosLocal2World(pos)
end

-------------------------------------------------------------

function BattlefieldDisplay:GetScaleSandbox()
    return self.localScaleSandbox
end

function BattlefieldDisplay:SetScaleSandbox(scale)
    if "number" == type(scale) then
        self.localScaleSandbox = cc.p(scale, scale)
    else
        self.localScaleSandbox.x = scale.x
        self.localScaleSandbox.y = scale.y
    end
    self.nodeSandbox:SetLocalScale(self.localScaleSandbox)
    self.scaleChanged = true
end

function BattlefieldDisplay:GetWorldScaleSandbox()
    return self.nodeSandbox:GetWorldScale()
end

-------------------------------------------------------------

function BattlefieldDisplay:GetAlpha()
    return self.nodeSandbox:GetLocalAlpha()
end

function BattlefieldDisplay:SetAlpha(alpha)
    self.nodeSandbox:SetLocalAlpha(alpha)
    self.alphaChanged = true
end

-------------------------------------------------------------

function BattlefieldDisplay:GetColor()
    return self.nodeSandbox:GetLocalColor()
end

function BattlefieldDisplay:SetColor(color)
    self.nodeSandbox:SetLocalColor(color)
    self.colorChanged = true
end

-------------------------------------------------------------

function BattlefieldDisplay:GetPosRoot(deltaPosSandbox, height)
    if nil == deltaPosSandbox and nil == height then
        return _PosPerspectiveToRoot(self.worldPosPerspectiveWithoutHeight, self.worldHeightPerspective)
    end

    deltaPosSandbox = deltaPosSandbox or cc.p(0, 0)
    height = height or 0

    self.nodeSandbox:SetLocalDeltaPos(deltaPosSandbox)

    local pos, height = _CalcPosPerspective(self.nodeSandbox:GetWorldPos(), self:GetWorldHeight() + height)
    pos = _PosPerspectiveToRoot(pos, height)

    self.nodeSandbox:SetLocalDeltaPos(cc.p(-deltaPosSandbox.x, -deltaPosSandbox.y))

    return pos
end

function BattlefieldDisplay:GetPosScreen(deltaPosSandbox, height)
    if nil == deltaPosSandbox and nil == height then
        return _PosPerspectiveToScreen(self.worldPosPerspectiveWithoutHeight, self.worldHeightPerspective)
    end

    deltaPosSandbox = deltaPosSandbox or cc.p(0, 0)
    height = height or 0

    self.nodeSandbox:SetLocalDeltaPos(deltaPosSandbox)

    local pos, height = _CalcPosPerspective(self.nodeSandbox:GetWorldPos(), self:GetWorldHeight() + height)
    pos = _PosPerspectiveToScreen(pos, height)

    self.nodeSandbox:SetLocalDeltaPos(cc.p(-deltaPosSandbox.x, -deltaPosSandbox.y))

    return pos 
end

-------------------------------------------------------------

function BattlefieldDisplay:Update(delta)
    if self.isContainer and #self.children <= 0 then return end
    if not self.isVisible then return end

    if nil ~= self.moveInfo.elapsed then
        self.moveInfo.elapsed = self.moveInfo.elapsed + delta   -- for FixMovingWhenParentChanged() use
    end

    self:UpdateSelf_(delta)

    local childrenToSort = self:UpdateChildren_(delta)

    if self.autoSortChildren and nil ~= next(childrenToSort) then
        BattleHelper.SortChildrenByPerspectiveVarChildLayer(self.nodeBattlefield, childrenToSort)
        -- BattleHelper.SortChildrenByPerspectiveVarRenderLayer(self.nodeBattlefield)
    end
end

function BattlefieldDisplay:UpdateSelf_(delta)
    self.posUpdated = false
    self.heightUpdated = false
    self.scaleUpdated = false
    self.colorUpdated = false
    self.alphaUpdated = false

    if self.actionTypes[BattleConstants.WolfActionType.POS] > 0 then self.posChanged = true end
    if self.actionTypes[BattleConstants.WolfActionType.SCALE] > 0 then self.scaleChanged = true end
    if self.actionTypes[BattleConstants.WolfActionType.COLOR] > 0 then self.colorChanged = true end
    if self.actionTypes[BattleConstants.WolfActionType.ALPHA] > 0 then self.alphaChanged = true end

    if nil ~= self.parent and self.parent.scaleUpdated and 0 ~= self.localHeight then
        self.heightChanged = true
    end
    
    if self.posChanged or self.heightChanged or nil ~= self.changeHeightInfo then
        self.needToBeSortedByParent = true

        if nil ~= self.changeHeightInfo then
            self:UpdateHeight_()
        end

        self:UpdatePosPerspective_()
        if self.scalePerspectiveEnabled then
            if _mathAbs(self.worldPosPerspectiveWithoutHeight.y - self.scaleUpdatedPosY) >= self.updateScalePosYThreshold then
                self.scaleChanged = true

                self.scaleUpdatedPosY = self.worldPosPerspectiveWithoutHeight.y
                self:GenNextUpdateScalePosYThreshold_()
            end
        end
    end

    if self.scaleChanged then
        self.localScaleSandbox = self.nodeSandbox:GetLocalScale()
        self:UpdateScalePerspective_()
    end

    if self.reCalcTransformNeeded then
        self.nodeBattlefield:OpCalculateTrans()
        self.reCalcTransformNeeded = false
    end

    if self.colorChanged or nil ~= self.darkenLightInfo then
        self:UpdateColor_(delta)
    end

    if self.alphaChanged then
        self:UpdateAlpha_()
    end

    if nil ~= self.changeShaderInfo then
        self:UpdateShader_(delta)
    end
end

function BattlefieldDisplay:UpdateChildren_(delta)
    local childrenToSort = {}
    for _, child in pairs(self.children) do
        if (not (child.isContainer and nil == next(child.children))) and (child.isVisible) then
            child:Update(delta)
            if child.needToBeSortedByParent then
                _tableInsert(childrenToSort, child.nodeBattlefield)
                child.needToBeSortedByParent = false
            end
        end
    end

    return childrenToSort
end

-------------------------------------------------------------

-- parent should check every child's state to determine sorting children is needed or not during Update()
function BattlefieldDisplay:IsParentNeedToSortChildren()
    return self.needToBeSortedByParent
end

-- when sorted, parent should reset children's state
function BattlefieldDisplay:OnSortedByParent()
    self.needToBeSortedByParent = false
end

---------------------------------------------------------------------------

function BattlefieldDisplay:Refresh()
    local function RefreshRecurse(disp)
        disp.posChanged = true
        disp.scaleChanged = true
        disp.colorChanged = true
        disp.needToBeSortedByParent = true
        disp.scaleUpdatedPosY = 99999

        for _, child in pairs(disp.children) do
            RefreshRecurse(child)
        end
    end

    RefreshRecurse(self)
end

---------------------------------------------------------------------------

function BattlefieldDisplay:UpdatePosPerspective_()
    self.worldPosPerspectiveWithoutHeight, self.worldHeightPerspective = _CalcPosPerspective(self.nodeSandbox:GetWorldPos(), self:GetWorldHeight())
    self.nodeBattlefield.sortPos = self.worldPosPerspectiveWithoutHeight

    if false == self.isContainer then
        local worldPosRoot = _PosPerspectiveToRoot(self.worldPosPerspectiveWithoutHeight, self.worldHeightPerspective)

        self.nodeBattlefield:OpSetLocalPos(self.nodeBattlefield:PosWorld2Parent(worldPosRoot))
        self.reCalcTransformNeeded = true
    end

    if self.posChanged then
        self.posUpdated = true
        self.posChanged = false
    end
    
    if self.heightChanged then
        self.heightUpdated = true
        self.heightChanged = false
    end

    for _, child in pairs(self.children) do
        child.posChanged = true
    end
end

function BattlefieldDisplay:UpdateScalePerspective_()
    if nil == self.parent then
        self.worldScaleSandbox = self.localScaleSandbox
    else
        self.worldScaleSandbox = cc.p(self.parent.worldScaleSandbox.x * self.localScaleSandbox.x, self.parent.worldScaleSandbox.y * self.localScaleSandbox.y)
    end

    if self.scalePerspectiveEnabled then
        self.worldScalePerspective = _CalcScalePerspective(self.nodeSandbox:GetWorldPos(), self:GetWorldHeight())
        self.worldScalePerspective.x = self.worldScalePerspective.x * self.worldScaleSandbox.x
        self.worldScalePerspective.y = self.worldScalePerspective.y * self.worldScaleSandbox.y
    
    elseif nil ~= self.parent and self.scaleInheritParent then
        self.worldScalePerspective.x = self.parent.worldScalePerspective.x * self.localScaleSandbox.x
        self.worldScalePerspective.y = self.parent.worldScalePerspective.y * self.localScaleSandbox.y
    
    else
        self.worldScalePerspective.x = self.worldScaleSandbox.x
        self.worldScalePerspective.y = self.worldScaleSandbox.y
    end

    if false == self.isContainer then
        local worldScaleRoot = _ScaleBattlefieldToRoot(self.worldScalePerspective)
        local localScalePerspective
        if nil ~= self.nodeBattlefield:GetParent() then
            local worldScaleRootParent = self.nodeBattlefield:GetParent():GetWorldScale()
            localScalePerspective = cc.p(   worldScaleRoot.x / worldScaleRootParent.x,
                                            worldScaleRoot.y / worldScaleRootParent.y)
        else
            localScalePerspective = cc.p(1, 1)
        end
    
        if _mathAbs(localScalePerspective.x - 1) <= 0.001 then
            localScalePerspective.x = 1
        end
        if _mathAbs(localScalePerspective.y - 1) <= 0.001 then
            localScalePerspective.y = 1
        end 
        self.nodeBattlefield:OpSetLocalScale(localScalePerspective)
        self.reCalcTransformNeeded = true
    end

    self.scaleUpdated = true
    self.scaleChanged = false

    for _, child in pairs(self.children) do
        child.scaleChanged = true
    end
end

function BattlefieldDisplay:GenNextUpdateScalePosYThreshold_()
    self.updateScalePosYThreshold = _mathRandom(10, 20)
end

function BattlefieldDisplay:UpdateColor_(delta)
    if nil ~= self.darkenLightInfo then
        self.darkenLightInfo.time = self.darkenLightInfo.time + delta
        
        if self.darkenLightInfo.time >= self.darkenLightInfo.duration then
            self.darkValue = self.darkenLightInfo.darkValue
            
            self.darkenLightInfo = nil

        else
            self.darkValue = self.darkenLightInfo.darkValueFrom +
                (self.darkenLightInfo.darkValue - self.darkenLightInfo.darkValueFrom) * (self.darkenLightInfo.time / self.darkenLightInfo.duration)
        end
    end

    local color = self.nodeSandbox:GetLocalColor()
    color = cc.c4b(color.r - self.darkValue, color.g - self.darkValue, color.b - self.darkValue, color.a)
    self.nodeBattlefield:SetLocalColor(color)

    if self.alphaChanged then
        self.alphaUpdated = true
    end
    self.colorUpdated = true

    self.colorChanged = false
    self.alphaChanged = false
end

function BattlefieldDisplay:UpdateAlpha_()
    self.nodeBattlefield:SetLocalAlpha(self.nodeSandbox:GetLocalColor().a)

    self.alphaUpdated = true

    self.alphaChanged = false
end

function BattlefieldDisplay:UpdateShader_(delta)
    self.changeShaderInfo.time = self.changeShaderInfo.time + delta
    
    local times
    if (self.changeShaderInfo.time >= self.changeShaderInfo.duration) then
        if self.changeShaderInfo.keep then
            if self.changeShaderInfo.reverse then
                times = 0
            else
                times = 1
            end
            self.nodeBattlefield:UseShader(self.changeShaderInfo.shaderType, true, self:GenerateShaderParamsStr_(times))
        else
            self.nodeBattlefield:UseShader(ShaderType.null, true)
        end

        local callback = self.changeShaderInfo.callback
        local callbackArgs = self.changeShaderInfo.callbackArgs

        self.changeShaderInfo = nil

        if nil ~= callback then
            callback(unpack{callbackArgs})
        end

    else
        times = self.changeShaderInfo.time / self.changeShaderInfo.duration
        if self.changeShaderInfo.reverse then
            times = 1 - times
        end
        self.nodeBattlefield:UseShader(self.changeShaderInfo.shaderType, true, self:GenerateShaderParamsStr_(times))
    end
end

function BattlefieldDisplay:GenerateShaderParamsStr_(times)
    if ShaderType.to_color == self.changeShaderInfo.shaderType then
        return  self.changeShaderInfo.shaderParams[1].r .. "," .. self.changeShaderInfo.shaderParams[1].g .. ","..
                self.changeShaderInfo.shaderParams[1].b .. "," .. times
    elseif ShaderType.glow == self.changeShaderInfo.shaderType then
        return  self.changeShaderInfo.shaderParams[1].r .. "," .. self.changeShaderInfo.shaderParams[1].g .. "," ..
                self.changeShaderInfo.shaderParams[1].b .. "," .. self.changeShaderInfo.shaderParams[2] .. "," .. times
    end

    return ""
end

function BattlefieldDisplay:UpdateHeight_()
    self:SetHeight(self.changeHeightInfo.node:GetLocalPos().x)
end

-------------------------------------------------------------

function BattlefieldDisplay:AddChild(node)
    self.nodeBattlefield:AddChild(node.nodeBattlefield)
    self.nodeSandbox:AddChild(node.nodeSandbox)

    local idx = _tableIndexOf(self.children, node)
    if false == idx then
        _tableInsert(self.children, node)
    end

    node:SetParent_(self)

    if self.autoSortChildren and #self.children > 1 then
        self:Refresh()
    else
        node:Refresh()
    end
end

function BattlefieldDisplay:AddChildAt(node, index)
    self.nodeBattlefield:AddChildAt(node.nodeBattlefield, index)
    self.nodeSandbox:AddChildAt(node.nodeSandbox, index)

    local idx = _tableIndexOf(self.children, node)
    if false == idx then
        _tableInsert(self.children, index + 1, node)
    end

    node:SetParent_(self)

    if self.autoSortChildren and #self.children > 1 then
        self:Refresh()
    else
        node:Refresh()
    end
end

function BattlefieldDisplay:SetParent_(parent)
    self.parent = parent

    if nil ~= parent then
        self:FixMovingWhenParentChanged()
        self:FixUpdateTimer()
    else
        self.nodeSandbox:FormatWorldInfo()
--        self.nodeSandbox:FormatWorldUpdateTimer()
    end
end

function BattlefieldDisplay:GetChildNum()
    return #self.children
end

function BattlefieldDisplay:GetChildAt(index)
    return self.children[index + 1]
end

function BattlefieldDisplay:FixMovingWhenParentChanged()
    if nil == self.moveAction or self.moveInfo.elapsed >= self.moveInfo.duration then
        return
    end

    local targetPos = nil
    if nil == self.nodeSandbox:GetParent() then
        targetPos = self.moveInfo.targetWorldPos
    else
        targetPos = self.nodeSandbox:GetParent():PosWorld2Local(self.moveInfo.targetWorldPos)
    end
    local duration = self.moveInfo.duration - self.moveInfo.elapsed
    local callback = self.moveInfo.callback
    local callbackArgs = self.moveInfo.callbackArgs

    self:StopMoveInSandbox(true)
    -- FixMovingWhenParentChanged()会丢失ease效果
    self:MoveInSandbox(targetPos, duration, nil, nil, callback, unpack(callbackArgs))
end

function BattlefieldDisplay:RemoveChild(node)
    local idx = _tableIndexOf(self.children, node)
    if false ~= idx then
        node.nodeSandbox:LeaveParent()
        node.nodeBattlefield:LeaveParent()

        _tableRemove(self.children, idx)

        node:SetParent_(nil)
    end
end

function BattlefieldDisplay:LeaveParent()
    if nil ~= self.parent then
        self.parent:RemoveChild(self)
    elseif nil ~= self.nodeBattlefield then
        self.nodeBattlefield:LeaveParent()
    end
end

-------------------------------------------------------------

-- run wolf.DoAction
function BattlefieldDisplay:RunAction(action, actionTypes, callback, ...)
    local args = {...}

    local function OnActionOver()
        if not self.actions then return end
        local idx = _tableIndexOf(self.actions, action)
        if false ~= idx then
            _tableRemove(self.actions, idx)
            for _, actionType in pairs(actionTypes) do
                self.actionTypes[actionType] = self.actionTypes[actionType] - 1
            end

            -- make sure node will be updated in the next frame
        
            if false ~= _tableIndexOf(actionTypes, BattleConstants.WolfActionType.POS) then self.posChanged = true end
            if false ~= _tableIndexOf(actionTypes, BattleConstants.WolfActionType.SCALE) then self.scaleChanged = true end
            if false ~= _tableIndexOf(actionTypes, BattleConstants.WolfActionType.ALPHA) then self.alphaChanged = true end
            if false ~= _tableIndexOf(actionTypes, BattleConstants.WolfActionType.COLOR) then self.colorChanged = true end
        end

        if nil ~= callback then
            callback(unpack(args))
        end
    end
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, OnActionOver)

    self.nodeSandbox:RunAction(action)

    _tableInsert(self.actions, action)
    for _, actionType in pairs(actionTypes) do
        self.actionTypes[actionType] = self.actionTypes[actionType] + 1
    end
end

function BattlefieldDisplay:StopAction(action, actionTypes, blockActionOverEvent)
    if not self.actions then return end
    local idx = _tableIndexOf(self.actions, action)
    if false ~= idx then
        if true == blockActionOverEvent then
            _tableRemove(self.actions, idx)
            for _, actionType in pairs(actionTypes) do
                self.actionTypes[actionType] = self.actionTypes[actionType] - 1
            end
        else
            -- the action will be removed from self.actions at OnActionOver()
        end
        self.nodeSandbox:RemoveAction(action, not blockActionOverEvent)
    end
end

function BattlefieldDisplay:StopAllActions()
    self.nodeSandbox:RemoveAllAction()
    self.actions = {}
end

-------------------------------------------------------------

function BattlefieldDisplay:MoveInSandbox(targetPos, duration, ease, easeParams, callback, ...)
    while nil ~= self.moveAction do
        self:StopMoveInSandbox(false)
    end

    if self.disposed then
        if nil ~= callback then callback(...) end
        return
    end

    local args = {...}

    self.moveInfo.targetPos = targetPos
    if nil == self.nodeSandbox:GetParent() then
        self.moveInfo.targetWorldPos = targetPos
    else
        self.moveInfo.targetWorldPos = self.nodeSandbox:GetParent():PosLocal2World(targetPos)
    end
    self.moveInfo.elapsed = 0
    self.moveInfo.duration = duration
    self.moveInfo.callback = callback
    self.moveInfo.callbackArgs = args

    local moveTo = wolf.DoMoveTo:Create(BattleHelper.GetDoActionDuration(duration), targetPos)
    
    local action = BattleHelper.CreateEase(moveTo, ease, easeParams)

    local function OnMoveFinished()
        self.moveAction = nil
        self.moveInfo = {}

        if nil ~= callback then
            callback(unpack(args))
        end
    end

    self:RunAction(action, {BattleConstants.WolfActionType.POS}, OnMoveFinished)

    self.moveAction = action

    return duration
end

function BattlefieldDisplay:StopMoveInSandbox(blockActionOverEvent)
    if nil ~= self.moveAction then
        self:StopAction(self.moveAction, {BattleConstants.WolfActionType.POS}, blockActionOverEvent)
        self.moveAction = nil
        self.moveInfo = {}
    end
end

-------------------------------------------------------------

function BattlefieldDisplay:ChangeShader(shaderType, shaderParams, duration, reverse, keep, callback, ...)
    while nil ~= self.changeShaderInfo do
        self:StopChangeShader(false)
    end

    if self.disposed then
        if nil ~= callback then callback(...) end
        return
    end

    if nil == reverse then reverse = false end
    if true == reverse then keep = false end
    if nil == keep then keep = false end

    self.changeShaderInfo = {}
    self.changeShaderInfo.shaderType = shaderType
    self.changeShaderInfo.shaderParams = shaderParams
    self.changeShaderInfo.duration = duration
    self.changeShaderInfo.reverse = reverse
    self.changeShaderInfo.keep = keep
    self.changeShaderInfo.time = 0
    self.changeShaderInfo.callback = callback
    self.changeShaderInfo.callbackArgs = args
end

function BattlefieldDisplay:StopChangeShader(blockActionOverEvent)
    self.nodeBattlefield:UseShader(ShaderType.null)
    
    if nil ~= self.changeShaderInfo then
        local changeShaderInfo = table.copy(self.changeShaderInfo)
        self.changeShaderInfo = nil

        if not blockActionOverEvent and nil ~= changeShaderInfo.callback then
            changeShaderInfo.callback(unpack(changeShaderInfo.callbackArgs))
        end
    end

end

function BattlefieldDisplay:ChangeHeight(height, duration, ease, easeParams, callback, ...)
    while nil ~= self.changeHeightInfo do
        self:StopChangeHeight(false)
    end

    if self.disposed then
        if nil ~= callback then callback(...) end
        return
    end

    if height == self.localHeight then
        if nil ~= callback then callback() end
        return
    end

    if duration <= 0 then
        self:SetHeight(height)
        if nil ~= callback then callback(...) end
    
    else
        self.changeHeightInfo = {}
        self.changeHeightInfo.node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.NODE)
        self.changeHeightInfo.node:SetLocalPos(cc.p(self.localHeight, 0))
        local args = {...}

        self.changeHeightInfo.moveAction = wolf.DoMoveTo:Create(BattleHelper.GetDoActionDuration(duration), cc.p(height, 0))
        if nil ~= ease then
            self.changeHeightInfo.moveAction = BattleHelper.CreateEase(self.changeHeightInfo.moveAction, ease, easeParams)
        end
        self.changeHeightInfo.moveAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            if self.changeHeightInfo then   -- not called by action removed during StopChangeHeight()
                self:UpdateHeight_()

                if self.changeHeightInfo.nodeUpdateTimerListener then
                    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, self.changeHeightInfo.nodeUpdateTimerListener)
                    self.changeHeightInfo.nodeUpdateTimerListener = nil
                end
                BattleMgrCur.GetWolfNodePool():RecycleNode(self.changeHeightInfo.node)
                self.changeHeightInfo.node = nil

                self.changeHeightInfo = nil
            end

            if nil ~= callback then
                callback(unpack(args))
            end
        end)

        if BattleHelper.isDoActionUsingUpdateTimer then 
            self.changeHeightInfo.node:SetUpdateTimer(BattleMgrCur.GetBattleRatio() * self.updateTimer)
            self.changeHeightInfo.nodeUpdateTimerListener = function(sender, ratio)
                self.changeHeightInfo.node:SetUpdateTimer(ratio)
            end
            BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, self.changeHeightInfo.nodeUpdateTimerListener)
        end

        self.changeHeightInfo.node:RunAction(self.changeHeightInfo.moveAction)
    end
end

function BattlefieldDisplay:StopChangeHeight(blockActionOverEvent)
    if nil ~= self.changeHeightInfo then
        self:UpdateHeight_()

        local changeHeightInfo = table.copy(self.changeHeightInfo)
        self.changeHeightInfo = nil

        changeHeightInfo.node:RemoveAction(changeHeightInfo.moveAction, not blockActionOverEvent)

        if changeHeightInfo.nodeUpdateTimerListener then 
            BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, changeHeightInfo.nodeUpdateTimerListener)
            changeHeightInfo.nodeUpdateTimerListener = nil
        end

        BattleMgrCur.GetWolfNodePool():RecycleNode(changeHeightInfo.node)
        changeHeightInfo.node = nil
    end
end

-------------------------------------------------------------

function BattlefieldDisplay:DarkenByModal(darkValue, duration)
    if darkValue == self.darkValue then
        self.darkenLightInfo = nil
        return
    end

    if nil == self.darkenLightInfo then
        self.darkenLightInfo = {}
    end
    
    self.darkenLightInfo.darkValueFrom = self.darkValue
    self.darkenLightInfo.darkValue = darkValue
    self.darkenLightInfo.time = 0
    self.darkenLightInfo.duration = duration
end

function BattlefieldDisplay:LightByModal(duration)
    if 0 == self.darkValue then
        self.darkenLightInfo = nil
        return
    end

    if nil == self.darkenLightInfo then
        self.darkenLightInfo = {}
    end
    
    self.darkenLightInfo.darkValueFrom = self.darkValue
    self.darkenLightInfo.darkValue = 0
    self.darkenLightInfo.time = 0
    self.darkenLightInfo.duration = duration
end

---------------------------------------------------------------

function BattlefieldDisplay:FadeIn(duration, callback)
    while nil ~= self.fadeAction do
        self:StopFade(false)
    end

    if self.disposed then
        if nil ~= callback then callback() end
        return
    end

    local function OnFadeInOver()
        self.fadeAction = nil
        if nil ~= callback then callback() end
    end

    self:Show()
    self.fadeAction = wolf.DoFadeIn:Create(BattleHelper.GetDoActionDuration(duration))
    self:RunAction(self.fadeAction, {BattleConstants.WolfActionType.ALPHA}, OnFadeInOver)
    
    return self.fadeAction
end

function BattlefieldDisplay:FadeOut(duration, callback)
    while nil ~= self.fadeAction do
        self:StopFade(false)
    end

    if self.disposed then
        if nil ~= callback then callback() end
        return
    end

    local function OnFadeOutOver()
        self.fadeAction = nil
        self:Hide()
        if nil ~= callback then callback() end 
    end

    self.fadeAction = wolf.DoFadeOut:Create(BattleHelper.GetDoActionDuration(duration))
    self:RunAction(self.fadeAction, {BattleConstants.WolfActionType.ALPHA}, OnFadeOutOver)
    
    return self.fadeAction
end

function BattlefieldDisplay:StopFade(blockActionOverEvent)
    if self.fadeAction then
        local fadeAction = self.fadeAction
        self.fadeAction = nil
        self:StopAction(fadeAction, {BattleConstants.WolfActionType.ALPHA}, blockActionOverEvent)
    end
end

-------------------------------------------------------------

function BattlefieldDisplay:SetUpdateTimerKeeping(updateTimerKeeping)
    self.updateTimerKeeping = updateTimerKeeping

    self:FixUpdateTimer()

    if self.updateTimerKeeping then
        if nil == self.onBattleRatioChangedFunc then
            self.onBattleRatioChangedFunc = function()
                self:FixUpdateTimer()
            end
            BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, self.onBattleRatioChangedFunc)
        end
    else
        if nil ~= self.onBattleRatioChangedFunc then
            BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, self.onBattleRatioChangedFunc)            
            self.onBattleRatioChangedFunc = nil
        end
    end
end

function BattlefieldDisplay:SetUpdateTimer(updateTimer)
    self.updateTimer = updateTimer

    self:FixUpdateTimer()
end

function BattlefieldDisplay:FixUpdateTimer()
    if self.updateTimerKeeping then
        local ratio = 1
        local parent = self.nodeBattlefield:GetParent()
        while parent do
            ratio = ratio * parent:GetUpdateTimer()
            parent = parent:GetParent()
        end

        self.nodeBattlefield:SetUpdateTimer(self.updateTimer / ratio)
    
    else
        self.nodeBattlefield:SetUpdateTimer(self.updateTimer)
    end

    for _, child in pairs(self.children) do
        child:FixUpdateTimer()
    end
end

-------------------------------------------------------------

function BattlefieldDisplay:TraceNodes()
    local function TraceNode(node, level)
        local n = node:GetChildNum()
        for i = 0, n - 1 do
            local str = ""
            for j = 1, level do
                str = str .. "  "
            end
            str = str .. node:GetChildAt(i):GetNodeName()
            print(str)
            TraceNode(node:GetChildAt(i), level + 1)
        end
    end
    TraceNode(self.nodeBattlefield, 0)
end

-------------------------------------------------------------

function BattlefieldDisplay:SearchOneNodeByName(name)
    local function Search(node)
        if node.name == name then
            return node
        else
            local nodeFound = nil
            for _, child in pairs(node.children) do
                nodeFound = Search(child)
                if nil ~= nodeFound then
                    return nodeFound
                end
            end

            return nil
        end
    end

    return Search(self)
end

function BattlefieldDisplay:SearchAllNodesByName(name)
    local results = {}

    local function Search(node)
        if node.name == name then
            _tableInsert(results, node)
        else
            for _, child in pairs(node.children) do
                Search(child)
            end
        end
    end

    Search(self)

    return results
end

---------------------------------------------------------------

return BattlefieldDisplay
