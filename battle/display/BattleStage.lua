BattleStage = BattleStage or {}

local _HALF_SCREEN_POS
local _HALF_SCREEN_DEFAULT_POS
local _SCREEN_SCALE_X

local _battlefieldRenderLayer

local _layoutMain

local _layerText
local _layerText_2

local _layerTerrain
local _layerStageEffectGroundLower
local _layerGround
local _layerStageEffectGroundUpper
local _layerUnits
local _layerStageEffectSkyLower
local _layerSky
local _layerStageEffectSkyUpper
local _layerTroopUI
local _layerDialogBubbleUI

local _modal
local _modalShowed
local _modalFade

local _camera

local _nodesOnGround
local _nodesInSky
local _nodesInUnitLayer
local _dialogBubbleUIs
local _troopUIs
local _bgs
local _texts

local _nodeSandboxRoot

local _randerLayerState
local _cameraFocusState

local _focusCameraEnabled
local _showModalEnabled
local _shakeScreenEnabled

local _stageEffects

local _p = cc.p
local _pAdd = cc.pAdd
local _pSub = cc.pSub
local _pMul = cc.pMul
local _tableInsert = table.insert
local _tableRemove = table.remove
local _tableIndexOf = table.indexof
local _tableRemoveByValue = table.removebyvalue

function BattleStage.Init()
    _HALF_SCREEN_POS = _p(wolf.SystemData:GetScreenW() / 2, wolf.SystemData:GetScreenH() / 2)
    _HALF_SCREEN_DEFAULT_POS = _p(wolf.SystemData:GetDefaultScreenW() / 2, wolf.SystemData:GetDefaultScreenH() / 2)
    _SCREEN_SCALE_X = wolf.SystemData:GetScaleX()
end

function BattleStage.Free()
    _HALF_SCREEN_POS = nil
    _HALF_SCREEN_DEFAULT_POS = nil
    _SCREEN_SCALE_X = nil
end

function BattleStage.Start(layoutMain, cameraParams, battleType)
    _layoutMain = layoutMain

    local layout = nil

    _layerText = display.newNode()
    layout = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_text")
    layout:AddChild(_layerText)

    _layerText_2 = display.newNode()
    layout = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_text_2")
    layout:AddChild(_layerText_2)

    _battlefieldRenderLayer = wolf.GameRoot:GetInstance():GetRootRenderLayerGame()
    _battlefieldRenderLayer:RemoveAllAction()
    _battlefieldRenderLayer:SetLocalPos(_p(0, 0))
    _battlefieldRenderLayer:SetLocalScale(1)

    local function AddLayer(layer)
        layer:SetLocalScale(_SCREEN_SCALE_X)
        display.getRootGame():AddChild(layer)
        layer:SetLocalPos(_HALF_SCREEN_POS)
    end

    _layerTerrain = display.newNode()
    -- _layerTerrain:SetCreateRenderLayer(true)
    AddLayer(_layerTerrain)

    _layerStageEffectGroundLower = display.newNode()
    -- _layerStageEffectGroundLower:SetCreateRenderLayer(true)
    AddLayer(_layerStageEffectGroundLower)

    _layerGround = display.newNode()
    -- _layerGround:SetCreateRenderLayer(true)
    AddLayer(_layerGround)

    _layerStageEffectGroundUpper = display.newNode()
    -- _layerStageEffectGroundUpper:SetCreateRenderLayer(true)
    AddLayer(_layerStageEffectGroundUpper)

    _layerUnits = display.newNode()
    -- _layerUnits:SetCreateRenderLayer(true)
    AddLayer(_layerUnits)

    _layerStageEffectSkyLower = display.newNode()
    -- _layerStageEffectSkyLower:SetCreateRenderLayer(true)
    AddLayer(_layerStageEffectSkyLower)

    _layerSky = display.newNode()
    -- _layerSky:SetCreateRenderLayer(true)
    AddLayer(_layerSky)

    _layerStageEffectSkyUpper = display.newNode()
    -- _layerStageEffectSkyUpper:SetCreateRenderLayer(true)
    AddLayer(_layerStageEffectSkyUpper)

    _layerTroopUI = display.newNode()
    -- _layerTroopUI:SetCreateRenderLayer(true)
    AddLayer(_layerTroopUI)

    _layerDialogBubbleUI = display.newNode()
    -- _layerDialogBubbleUI:SetCreateRenderLayer(true)
    AddLayer(_layerDialogBubbleUI)

    _modal = display.newNode()
    _modal:SetLocalAlpha(0)

    _modalShowed = false
    _modalFade = nil

    _camera = BattleCls.CBattleCamera.new(
        cameraParams.fieldOfView,
        cameraParams.pos,
        cameraParams.rotate,
        cameraParams.scaleBase,
        cameraParams.scaleByDistance,
        cameraParams.scaleRatio,
        cameraParams.heightRatio,
        cameraParams.lookAt)

    _stageEffects = {}

    _nodesOnGround = {}
    _nodesInSky = {}
    _nodesInUnitLayer = {}
    _dialogBubbleUIs = {}
    _troopUIs = {}
    _bgs = {}
    _texts = {}

    _nodeSandboxRoot = display.newNode()

    BattleStage.UpdateBattleRatio_(nil, BattleMgrCur.GetBattleRatio())
    BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, BattleStage.UpdateBattleRatio_)

    BattleStage.SkyEffectSortFuncs = {} 

    BattleStage.SetStageByBattleType_(battleType)

    _randerLayerState = {}
    _randerLayerState.shakeAmplitude = nil
    _randerLayerState.focusAction = nil
    _randerLayerState.pos = _p(0, 0)
    _randerLayerState.hideTerrain = false

    _cameraFocusState = {}
    _cameraFocusState.pos = _p(0, 0)
    _cameraFocusState.height = 0

    local sliderCameraX = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_ui_lb/Panel_controller/Slider_camera_x/Scroll")
    local sliderCameraY = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_ui_lb/Panel_controller/Slider_camera_y/Scroll")
    local sliderCameraZ = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_ui_lb/Panel_controller/Slider_camera_z/Scroll")
    sliderCameraX:SetDataLength(8000)
    sliderCameraY:SetDataLength(8000)
    sliderCameraZ:SetDataLength(8000)
    sliderCameraX:SetCurScroll(_camera:GetCCCamera():getPosition3D().x + sliderCameraX:GetDataLength() / 2)
    sliderCameraY:SetCurScroll(_camera:GetCCCamera():getPosition3D().y + sliderCameraY:GetDataLength() / 2)
    sliderCameraZ:SetCurScroll(_camera:GetCCCamera():getPosition3D().z + sliderCameraZ:GetDataLength() / 2)
    sliderCameraX:AddEventLua(Evt.Evt_Core_UI_Scroll_Num_Change_Timer, function() BattleStage.ChangeCameraLocation() end)
    sliderCameraY:AddEventLua(Evt.Evt_Core_UI_Scroll_Num_Change_Timer, function() BattleStage.ChangeCameraLocation() end)
    sliderCameraZ:AddEventLua(Evt.Evt_Core_UI_Scroll_Num_Change_Timer, function() BattleStage.ChangeCameraLocation() end)
end

function BattleStage.SetStageByBattleType_(battleType)
    if BattleHelper.IsMacroBattleType(battleType) then
        _focusCameraEnabled = false
        _showModalEnabled = false
        _shakeScreenEnabled = false
    
    else
        _focusCameraEnabled = true
        _showModalEnabled = true
        _shakeScreenEnabled = true
    end
end

function BattleStage.End()
    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, BattleStage.UpdateBattleRatio_)

    for node, _ in pairs(_nodesOnGround) do
        if not node.disposed then
            node:Dispose()
        end
    end
    for node, _ in pairs(_nodesInSky) do
        if not node.disposed then
            node:Dispose()
        end
    end
    for node, _ in pairs(_nodesInUnitLayer) do
        if not node.disposed then
            node:Dispose()
        end
    end
    _nodesOnGround = nil
    _nodesInSky = nil
    _nodesInUnitLayer = nil

    for _, node in pairs(_stageEffects) do
        if not node.disposed then
            node:Dispose()
        end
    end
    _stageEffects = nil

    for _, ui in pairs(_troopUIs) do
        if not ui.disposed then
            ui:Dispose()
        end
    end
    for _, ui in pairs(_dialogBubbleUIs) do
        if not ui.disposed then
            ui:Dispose()
        end
    end
    _troopUIs = nil
    _dialogBubbleUIs = nil

    for _, bg in pairs(_bgs) do
        bg:Dispose()
    end
    _bgs = nil

    for i = #_texts, 1, -1 do
        _texts[i]:Stop(true)
    end
    _texts = nil

    _nodeSandboxRoot:UnActive()
    _nodeSandboxRoot = nil

    BattleStage.SkyEffectSortFuncs = nil

    _camera:Dispose()
    _camera = nil

    _layerText:LeaveParent()
    _layerText:UnActive()
    _layerText = nil

    _layerText_2:LeaveParent()
    _layerText_2:UnActive()
    _layerText_2 = nil

    _layerDialogBubbleUI:LeaveParent()
    _layerDialogBubbleUI:UnActive()
    _layerDialogBubbleUI = nil

    _layerTroopUI:LeaveParent()
    _layerTroopUI:UnActive()
    _layerTroopUI = nil

    _layerStageEffectSkyUpper:LeaveParent()
    _layerStageEffectSkyUpper:UnActive()
    _layerStageEffectSkyUpper = nil

    _layerSky:LeaveParent()
    _layerSky:UnActive()
    _layerSky = nil

    _layerStageEffectSkyLower:LeaveParent()
    _layerStageEffectSkyLower:UnActive()
    _layerStageEffectSkyLower = nil

    _layerUnits:LeaveParent()
    _layerUnits:UnActive()
    _layerUnits = nil

    _layerStageEffectGroundUpper:LeaveParent()
    _layerStageEffectGroundUpper:UnActive()
    _layerStageEffectGroundUpper = nil

    _layerGround:LeaveParent()
    _layerGround:UnActive()
    _layerGround = nil

    _layerStageEffectGroundLower:LeaveParent()
    _layerStageEffectGroundLower:UnActive()
    _layerStageEffectGroundLower = nil

    _layerTerrain:LeaveParent()
    _layerTerrain:UnActive()
    _layerTerrain = nil

    _modal:RemoveAllAction()
    _modal:UnActive()
    _modal = nil

    _modalShowed = nil
    _modalFade = nil

    _battlefieldRenderLayer:RemoveAllAction()
    _battlefieldRenderLayer = nil
    wolf.GameRoot:GetInstance():ResetRenderLayer()

    _layoutMain = nil

    _randerLayerState = nil
    _cameraFocusState = nil

    _focusCameraEnabled = nil
    _showModalEnabled = nil
    _shakeScreenEnabled = nil
end

-------------------------------------------------------------

function BattleStage.UpdateBattleRatio_(_, ratio)
    _layerText:SetUpdateTimer(ratio)
    _layerText_2:SetUpdateTimer(ratio)
    _layerTroopUI:SetUpdateTimer(ratio)
    _layerStageEffectSkyUpper:SetUpdateTimer(ratio)
    _layerSky:SetUpdateTimer(ratio)
    _layerStageEffectSkyLower:SetUpdateTimer(ratio)
    _layerUnits:SetUpdateTimer(ratio)
    _layerStageEffectGroundUpper:SetUpdateTimer(ratio)
    _layerGround:SetUpdateTimer(ratio)
    _layerStageEffectGroundLower:SetUpdateTimer(ratio)
    _layerTerrain:SetUpdateTimer(ratio)

    _nodeSandboxRoot:SetUpdateTimer(ratio)
end

-------------------------------------------------------------

function BattleStage.GetRootScale()
    return _SCREEN_SCALE_X
end

-------------------------------------------------------------

function BattleStage.AddNodeToLayer(layer, node, whole)
    if BattleConstants.EffectLayer.UPPER == layer then
        BattleStage.AddNodeToSky(node, whole)
    elseif BattleConstants.EffectLayer.LOWER == layer then
        BattleStage.AddNodeToGround(node, whole)
    elseif BattleConstants.EffectLayer.UNIT_LAYER == layer then
        BattleStage.AddNodeToUnitLayer(node, whole)
    end
end

function BattleStage.RemoveNodeFromLayer(layer, node, autoDispose)
    if BattleConstants.EffectLayer.UPPER == layer then
        BattleStage.RemoveNodeFromSky(node, autoDispose)
    elseif BattleConstants.EffectLayer.LOWER == layer then
        BattleStage.RemoveNodeFromGround(node, autoDispose)
    elseif BattleConstants.EffectLayer.UNIT_LAYER == layer then
        BattleStage.RemoveNodeFromUnitLayer(node, autoDispose)
    end
end

-------------------------------------------------------------

function BattleStage.AddNodeToSky(node, whole)
    if nil == whole then whole = true end

    if nil == _nodesInSky[node] then
        _layerSky:AddChild(node:GetNodeBattlefield())
        BattleStage.HandleAddNodeBattlefield_(node, whole)
    end

    _nodesInSky[node] = whole
end

function BattleStage.RemoveNodeFromSky(node, autoDispose)
    if nil ~= _nodesInSky[node] then
        if not node.disposed then
            node:GetNodeBattlefield():LeaveParent()

            BattleStage.HandleRemoveNodeBattlefield_(node, _nodesInSky[node])

            if false ~= autoDispose then
                node:Dispose()
            end
        end

        _nodesInSky[node] = nil
    end
end

function BattleStage.AddNodeToGround(node, whole)
    if nil == whole then whole = true end

    if nil == _nodesInSky[node] then
        _layerGround:AddChild(node:GetNodeBattlefield())
        BattleStage.HandleAddNodeBattlefield_(node, whole)
    end

    _nodesOnGround[node] = whole
end

function BattleStage.RemoveNodeFromGround(node, autoDispose)
    if nil ~= _nodesOnGround[node] then
        if not node.disposed then
            node:GetNodeBattlefield():LeaveParent()

            BattleStage.HandleRemoveNodeBattlefield_(node, _nodesOnGround[node])

            if false ~= autoDispose then
                node:Dispose()               
            end
        end

        _nodesOnGround[node] = nil
    end
end

function BattleStage.AddNodeToUnitLayer(node, whole)
    if nil == whole then whole = true end

    if nil == _nodesInSky[node] then
        _layerUnits:AddChild(node:GetNodeBattlefield())
        BattleStage.HandleAddNodeBattlefield_(node, whole)
    end

    _nodesInUnitLayer[node] = whole
end

function BattleStage.RemoveNodeFromUnitLayer(node, autoDispose)
    if nil ~= _nodesInUnitLayer[node] then
        if not node.disposed then
            node:GetNodeBattlefield():LeaveParent()

            BattleStage.HandleRemoveNodeBattlefield_(node, _nodesInUnitLayer[node])

            if false ~= autoDispose then
                node:Dispose()
            end    
        end

        _nodesInUnitLayer[node] = nil
    end
end

-------------------------------------------------------------

function BattleStage.RemoveNodeAuto(node, autoDispose)
    if nil ~= _nodesInUnitLayer[node] then
        BattleStage.RemoveNodeFromUnitLayer(node, autoDispose)
    elseif nil ~= _nodesInSky[node] then
        BattleStage.RemoveNodeFromSky(node, autoDispose)
    elseif nil ~= _nodesOnGround[node] then
        BattleStage.RemoveNodeFromGround(node, autoDispose)
    end
end

-------------------------------------------------------------

function BattleStage.AddTroopUI(ui)
--    assert(iskindof(ui, "BattlefieldDisplay"))

    _tableInsert(_troopUIs, ui)
    BattleStage.HandleAddNodeBattlefield_(ui, false)

    _layerTroopUI:AddChild(ui:GetNodeBattlefield())
end

function BattleStage.RemoveTroopUI(ui)
--    assert(iskindof(ui, "BattlefieldDisplay"))

    local idx = table.indexof(_troopUIs, ui)
    if false ~= idx then
        BattleStage.HandleRemoveNodeBattlefield_(ui, false)

        ui:GetNodeBattlefield():LeaveParent()
        _tableRemove(_troopUIs, idx)
    end
end

function BattleStage.AddDialogBubbleUI(ui)
--    assert(iskindof(ui, "BattlefieldDisplay"))

    _tableInsert(_dialogBubbleUIs, ui)
    BattleStage.HandleAddNodeBattlefield_(ui, false)

    _layerDialogBubbleUI:AddChild(ui:GetNodeBattlefield())
end

function BattleStage.RemoveDialogBubbleUI(ui)
--    assert(iskindof(ui, "BattlefieldDisplay"))

    local idx = table.indexof(_dialogBubbleUIs, ui)
    if false ~= idx then
        BattleStage.HandleRemoveNodeBattlefield_(ui, false)

        ui:GetNodeBattlefield():LeaveParent()
        _tableRemove(_dialogBubbleUIs, idx)
    end
end

-------------------------------------------------------------

function BattleStage.HandleAddNodeBattlefield_(node, whole)
    -- node:GetNodeBattlefield():SetRenderLayer(0)

    if whole then
        _nodeSandboxRoot:AddChild(node:GetNodeSandbox())
    end

    node:Refresh()

    node:FixMovingWhenParentChanged()
    node:FixUpdateTimer()
end

function BattleStage.HandleRemoveNodeBattlefield_(node, whole)
    if whole then
        node:GetNodeSandbox():LeaveParent()
    end
end

-------------------------------------------------------------

function BattleStage.AddStageEffect(node, layer)
--    assert(iskindof(node, "StageEffectDisplay"))

    if nil == layer then layer = BattleConstants.EffectLayer.LOWER end

    if not table.indexof(_stageEffects, node) then
        _tableInsert(_stageEffects, node)
    end

    if 1 == layer then
        _layerStageEffectSkyUpper:AddChild(node:GetNode())
    elseif 2 == layer then 
        _layerStageEffectSkyLower:AddChild(node:GetNode())
    elseif 3 == layer then
        _layerStageEffectGroundUpper:AddChild(node:GetNode())
    elseif 4 == layer then
        _layerStageEffectGroundLower:AddChild(node:GetNode())
    end
end

function BattleStage.RemoveStageEffect(node, autoDispose)
--    assert(iskindof(node, "StageEffectDisplay"))

    local idx = table.indexof(_stageEffects, node)
    if false ~= idx then
        if not node.disposed then
            node:GetNode():LeaveParent()
        end
        _tableRemove(_stageEffects, idx)

        if false ~= autoDispose and not node.disposed then
            node:Dispose()
        end
    end
end

-------------------------------------------------------------

function BattleStage.AddText(textNode, level)
    if 1 == level then
        _layerText:AddChild(textNode.node)
    elseif 2 == level then
        _layerText_2:AddChild(textNode.node)
    end

    _tableInsert(_texts, textNode)
end

function BattleStage.RemoveText(textNode)
    textNode.node:LeaveParent()

    _tableRemoveByValue(_texts, textNode, false)
end

-------------------------------------------------------------

function BattleStage.SetBG(node, scale, toCenter)
    if nil == scale then scale = 1 end
    if nil == toCenter then toCenter = false end

    for _, bg in pairs(_bgs) do
        bg:Dispose()
    end

    _bgs = {}

    if node then
        local bg = BattleCls.CBattlefieldDisplay.new()
        bg:Init(node)
        bg.scalePerspectiveEnabled = false

        bg:SetScaleSandbox(scale)
        if toCenter then
            bg:SetPosSandbox(_camera.lookAt)
        end

        _layerTerrain:AddChild(bg.nodeBattlefield)
        _tableInsert(_bgs, bg)
    end
end

function BattleStage.ChangeBG(node, scale, toCenter, duration, callback)
    if nil == scale then scale = 1 end
    if nil == toCenter then toCenter = false end

    assert(1 == #_bgs)

    local bg = BattleCls.CBattlefieldDisplay.new()
    bg:Init(node)
    bg.scalePerspectiveEnabled = false
    bg:SetAlpha(0)

    bg:SetScaleSandbox(scale)
    if toCenter then
        bg:SetPosSandbox(_camera.lookAt)
    end

    _layerTerrain:AddChild(bg:GetNodeBattlefield())
    _tableInsert(_bgs, bg)

    _bgs[1]:FadeOut(duration)
    _bgs[2]:FadeIn(duration, callback)

    return bg
end

function BattleStage.RestoreBG(duration, callback)
    assert(2 == #_bgs)

    _bgs[2]:FadeOut(duration, function()
        _bgs[2]:Dispose()
        _tableRemove(_bgs, 2)
    end)
    _bgs[1]:FadeIn(duration, callback)
end

function BattleStage.AddBGMark(mark)
    assert(#_bgs >= 1)
--    assert(iskindof(mark, "BattlefieldDisplay"))

    _bgs[1]:AddChild(mark)
end

function BattleStage.RemoveBGMark(mark, autoDispose)
--    assert(iskindof(mark, "BattlefieldDisplay"))

    mark:LeaveParent()

    if false ~= autoDispose then
        mark:Dispose()
    end
end

-------------------------------------------------------------
--展示释放技能时候的英雄特写
function BattleStage.ShowModal(troopLocsUpModal, callback)
    if not _showModalEnabled then
        if nil ~= callback then callback() end
        return
    end  

    BattleHelper.Trace("ShowModal")

    local function Func()
        BattleHelper.Trace("ShowModal Finished")

        _modalFade = nil

        if nil ~= callback then callback() end
    end

    local darkenDuration = (255 - _modal:GetWorldColor().a) / 255 * 0.2 / BattleMgr.ratio
    local lightDuration = 0.2 / BattleMgr.ratio - darkenDuration

    if nil ~= _modalFade then
        _modal:RemoveAction(_modalFade, true)
    end

    _modalFade = wolf.DoFadeIn:Create(darkenDuration)
    _modalFade:AddEventLua(Evt.Evt_Core_DoAction_Over, Func)
    _modal:RunAction(_modalFade)

    local tint = wolf.DoTintTo:Create(darkenDuration, 40, 40, 40)
    local fade = wolf.DoFadeOut:Create(darkenDuration)
    local darker =  wolf.DoSpawn:Create(tint, fade)

    BattleUI.panelBattleInfo:RemoveAllAction()
    BattleUI.panelSectionScore:RemoveAllAction()
    BattleUI.panelPlayerAtt:RemoveAllAction()
    BattleUI.panelPlayerDef:RemoveAllAction()
    BattleUI.panelBattleInfo:RunAction(darker:Clone())
    BattleUI.panelSectionScore:RunAction(darker:Clone())
    BattleUI.panelPlayerAtt:RunAction(darker:Clone())
    BattleUI.panelPlayerDef:RunAction(darker)

    for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
        if false ~= table.indexof(troopLocsUpModal, troopEntity:GetLoc()) then
            troopEntity:GetDisplay():LightByModal(lightDuration)
            troopEntity:GetUI():LightByModal(lightDuration)
        else
            troopEntity:GetDisplay():DarkenByModal(255 * 0.7, darkenDuration)
            troopEntity:GetUI():DarkenByModal(255 * 0.7, darkenDuration)
        end
    end

    for _, bg in pairs(_bgs) do
        bg:DarkenByModal(255 * 0.7, darkenDuration)
    end

    _modalShowed = true
end

function BattleStage.AddTroopUpModal(troopLoc)
    if _showModalEnabled and _modalShowed then
        local lightDuration = (_modal:GetWorldColor().a / 255 * 0.2) / BattleMgr.ratio

        local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(troopLoc)
        troopEntity:GetDisplay():LightByModal(lightDuration)
        troopEntity:GetUI():LightByModal(lightDuration)
    end
end

function BattleStage.HideModal(callback)
    if not _showModalEnabled then
        if nil ~= callback then callback() end
        return
    end

    BattleHelper.Trace("HideModal")
    
    local function Func()
        BattleHelper.Trace("HideModal Finished")
    
        _modalFade = nil
    
        if nil ~= callback then callback() end
    end
    
    local lightDuration = _modal:GetWorldColor().a / 255 * 0.3 / BattleMgr.ratio
    
    if nil ~= _modalFade then
        _modal:RemoveAction(_modalFade, true)
    end
    
    _modalFade = wolf.DoFadeOut:Create(lightDuration)
    _modalFade:AddEventLua(Evt.Evt_Core_DoAction_Over, Func)
    _modal:RunAction(_modalFade)
    
    local tint = wolf.DoTintTo:Create(lightDuration, 255, 255, 255)
    local fade = wolf.DoFadeIn:Create(lightDuration)
    local lighter = wolf.DoSpawn:Create(tint, fade)
    
    BattleUI.panelBattleInfo:RemoveAllAction()
    BattleUI.panelSectionScore:RemoveAllAction()
    BattleUI.panelPlayerAtt:RemoveAllAction()
    BattleUI.panelPlayerDef:RemoveAllAction()
    BattleUI.panelBattleInfo:RunAction(lighter:Clone())
    BattleUI.panelSectionScore:RunAction(lighter:Clone())
    BattleUI.panelPlayerAtt:RunAction(lighter:Clone())
    BattleUI.panelPlayerDef:RunAction(lighter)

    if _showModalEnabled then
        for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            troopEntity:GetDisplay():LightByModal(lightDuration)
            troopEntity:GetUI():LightByModal(lightDuration)
        end
    end

    for _, bg in pairs(_bgs) do
        bg:LightByModal(lightDuration)
    end
    
    _modalShowed = false
end

-------------------------------------------------------------

function BattleStage.Update(delta)
    BattleStage.UpdateNodes_(delta)
    BattleStage.SortChildren_()
end

function BattleStage.UpdateNodes_(delta)
    for _, node in pairs(_stageEffects) do
        node:Update(delta)
    end

    for node, whole in pairs(_nodesInSky) do
        if true == whole then
            node:Update(delta)
        end
    end

    for node, whole in pairs(_nodesOnGround) do
        if true == whole then
            node:Update(delta)
        end
    end

    for node, whole in pairs(_nodesInUnitLayer) do
        if true == whole then
            node:Update(delta)
        end
    end

    for _, bg in pairs(_bgs) do
        bg:Update(delta)
    end
end

function BattleStage.SortChildren_()
    local nodesToSort = {}
    for node, whole in pairs(_nodesInUnitLayer) do
        if node:IsParentNeedToSortChildren() then
            _tableInsert(nodesToSort, node:GetNodeBattlefield())
            node:OnSortedByParent()
        end
    end
    if nil ~= next(nodesToSort) then
        BattleHelper.SortChildrenByPerspectiveVarChildLayer(_layerUnits, nodesToSort)
    end

    local troopUIsToSort = {}
    for _, ui in pairs(_troopUIs) do
        if ui:IsParentNeedToSortChildren() then
            _tableInsert(troopUIsToSort, ui:GetNodeBattlefield())
            ui:OnSortedByParent()
        end
    end
    if nil ~= next(troopUIsToSort) then
        BattleHelper.SortChildrenByPerspectiveVarChildLayer(_layerTroopUI, troopUIsToSort)
    end

    ----------------------------------------------------------------

    local nodesToSort = {}
    for node, _ in pairs(_nodesInSky) do
        if node:IsParentNeedToSortChildren() then
            _tableInsert(nodesToSort, node:GetNodeBattlefield())
            node:OnSortedByParent()
        end
    end
    if nil ~= next(nodesToSort) then
        for node, _ in pairs(_nodesInSky) do
            node.distanceFromCamera = nil
        end

        local function SortChildrenByPerspectiveByCamera(node1, node2)
            if not node1.topWhenSorted and node2.topWhenSorted then
                return true
            elseif node1.topWhenSorted and not node2.topWhenSorted then
                return false
            end
            if not node1.bottomWhenSorted and node2.bottomWhenSorted then
                return false
            elseif node1.bottomWhenSorted and not node2.bottomWhenSorted then
                return true
            end

            local result
            for _, sortFunc in pairs(BattleStage.SkyEffectSortFuncs) do
                result = sortFunc(node1, node2)
                if nil ~= result then return result end
            end

            if nil == node1.owner.distanceFromCamera then
                node1.owner.distanceFromCamera = _camera:GetDistanceSquared(node1.owner:GetWorldPosSandbox(), node1.owner:GetWorldHeight())
            end
            if nil == node2.owner.distanceFromCamera then
                node2.owner.distanceFromCamera = _camera:GetDistanceSquared(node2.owner:GetWorldPosSandbox(), node2.owner:GetWorldHeight())
            end

            if node1.owner.distanceFromCamera > node2.owner.distanceFromCamera then
                return true
            else
                return false
            end
        end

        BattleHelper.SortChildrenByPerspectiveVarChildLayer(_layerSky, nodesToSort, SortChildrenByPerspectiveByCamera)
    end

    ----------------------------------------------------------------

    local nodesToSort = {}
    for node, _ in pairs(_nodesOnGround) do
        if node:IsParentNeedToSortChildren() then
            _tableInsert(nodesToSort, node:GetNodeBattlefield())
            node:OnSortedByParent()
        end
    end
    if nil ~= next(nodesToSort) then
        BattleHelper.SortChildrenByPerspectiveVarChildLayer(_layerGround, nodesToSort)
    end

    ----------------------------------------------------------------

    BattleHelper.SortChildrenByPerspectiveVarChildLayer(_layerDialogBubbleUI)
end

-------------------------------------------------------------

function BattleStage.GetCamera()
    return _camera
end

-------------------------------------------------------------

function BattleStage.CalcPosPerspective(worldPosSandbox, worldHeightSandbox)
    return _camera:GetPosCamera(worldPosSandbox, worldHeightSandbox)
end

function BattleStage.PosPerspectiveToRoot(worldPosPerspectiveWithoutHeight, worldHeightPerspective)
    return _pAdd(_layerTerrain:PosLocal2World(_pSub(worldPosPerspectiveWithoutHeight, _HALF_SCREEN_DEFAULT_POS)), _p(0, worldHeightPerspective * _SCREEN_SCALE_X))
end

function BattleStage.PosPerspectiveToScreen(worldPosPerspectiveWithoutHeight, worldHeightPerspective)
    return _battlefieldRenderLayer:PosLocal2World(BattleStage.PosPerspectiveToRoot(worldPosPerspectiveWithoutHeight, worldHeightPerspective))
end

-------------------------------------------------------------

function BattleStage.CalcScalePerspective(worldPosSandbox, height, posBattlefield)
    return _camera:GetScaleCamera(worldPosSandbox, height, posBattlefield)
end

function BattleStage.ScaleBattlefieldToRoot(scalePerspective)
    return _pMul(scalePerspective, _SCREEN_SCALE_X)
end

function BattleStage.ScalePerspectiveToScreen(scalePerspective)
    local scaleChild = BattleStage.ScaleBattlefieldToRoot(scalePerspective)
    local scaleParent = _battlefieldRenderLayer:GetLocalScale()
    return cc.p(scaleParent.x * scaleChild.x, scaleParent.y * scaleChild.y)
end

-------------------------------------------------------------

function BattleStage.ShakeScreen(amplitude)
    if not _shakeScreenEnabled then return end
    if nil ~= _randerLayerState.focusAction then return end

    if nil ~= _randerLayerState.shakeAmplitude and _randerLayerState.shakeAmplitude > amplitude then return end

    _battlefieldRenderLayer:RemoveAllAction()
    _battlefieldRenderLayer:SetLocalPos(_randerLayerState.pos)

    local shakeAmplitude
    local shakeTime
    if BattleConstants.ShakeScreenAmplitude.WEAK == amplitude then
        shakeAmplitude = 4
        shakeTime = 1
    elseif BattleConstants.ShakeScreenAmplitude.MIDDLE == amplitude then
        shakeAmplitude = 8
        shakeTime = 1
    elseif BattleConstants.ShakeScreenAmplitude.STRONG == amplitude then
        shakeAmplitude = 14
        shakeTime = 2
    end

    shakeAmplitude = shakeAmplitude * _SCREEN_SCALE_X

    local shake = wolf.DoSequence:Create(
        wolf.DoMoveBy:Create(0.03, _p(shakeAmplitude / 2, shakeAmplitude / 2)),
        wolf.DoMoveBy:Create(0.03, _p(0, - shakeAmplitude)),
        wolf.DoMoveBy:Create(0.03, _p(- shakeAmplitude, 0)),
        wolf.DoMoveBy:Create(0.03, _p(0, shakeAmplitude)),
        wolf.DoMoveBy:Create(0.03, _p(shakeAmplitude / 2, - shakeAmplitude / 2)))
    if shakeTime > 1 then
        shake = wolf.DoRepeat:Create(shake, shakeTime)
    end

    shake:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        _randerLayerState.shakeAmplitude = nil
    end)

    _battlefieldRenderLayer:RunAction(shake)
end

function BattleStage.FocusCamera(worldPosSandbox, height, scale, duration, screenOffsetRatio, hideTerrain, callback)
    if not _focusCameraEnabled then
        if nil ~= callback then callback() end
        return
    end

    if nil == worldPosSandbox then worldPosSandbox = _cameraFocusState.pos end
    if nil == height then height = _cameraFocusState.height end
    if nil == scale then scale = _battlefieldRenderLayer:GetLocalScale().x end
    if nil == screenOffsetRatio then screenOffsetRatio = _p(0, 0) end
    if nil == hideTerrain then hideTerrain = false end

    if nil ~= _randerLayerState.focusAction then
        _battlefieldRenderLayer:RemoveAction(_randerLayerState.focusAction, true)
        _randerLayerState.focusAction = nil
    end
    
    _battlefieldRenderLayer:RemoveAllAction()

    _cameraFocusState.pos = worldPosSandbox
    _cameraFocusState.height = height

    local originalScale = _battlefieldRenderLayer:GetLocalScale().x
    _battlefieldRenderLayer:SetLocalScale(scale)

    local focusPos = BattleStage.PosPerspectiveToScreen(BattleStage.CalcPosPerspective(_pAdd(worldPosSandbox, _camera.lookAt), height))
    local deltaPos = _pSub(_p(_HALF_SCREEN_POS.x * (1 + screenOffsetRatio.x), _HALF_SCREEN_POS.y * (1 + screenOffsetRatio.y)), focusPos)
    local targetPos = _pAdd(_battlefieldRenderLayer:GetLocalPos(), deltaPos)

    _battlefieldRenderLayer:SetLocalScale(originalScale)

    if nil == duration or duration <= 0 then
        _battlefieldRenderLayer:SetLocalPos(targetPos)
        _battlefieldRenderLayer:SetLocalScale(scale)

        if nil ~= callback then callback() end

    else
        local focusMove = wolf.DoMoveTo:Create(duration / BattleMgrCur.GetBattleRatio(), targetPos)
        local zoomIn = wolf.DoScaleTo:Create(duration / BattleMgrCur.GetBattleRatio(), scale)
        local spawn = wolf.DoSpawn:Create(focusMove, zoomIn)

        spawn:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            _randerLayerState.focusAction = nil
            if nil ~= callback then callback() end
        end)

        _randerLayerState.focusAction = spawn
        _battlefieldRenderLayer:RunAction(spawn)
    end

    if hideTerrain then
        _layerTerrain:RemoveAllAction()
        local dark = wolf.DoTintTo:Create(BattleHelper.GetDoActionDuration(duration / 3), 0, 0, 0)
        _layerTerrain:RunAction(dark)
    end

    for _, bg in pairs(_bgs) do
        bg:ChangeHeight(height, duration)
    end

    _randerLayerState.pos = targetPos
    _randerLayerState.hideTerrain = hideTerrain
end

function BattleStage.UnFocusCamera(duration, callback)
    if not _focusCameraEnabled then
        if nil ~= callback then callback() end
        return
    end

    if nil ~= _randerLayerState.focusAction then
        _battlefieldRenderLayer:RemoveAction(_randerLayerState.focusAction, true)
        _randerLayerState.focusAction = nil
    end

    _battlefieldRenderLayer:RemoveAllAction()
    _battlefieldRenderLayer:SetLocalPos(_randerLayerState.pos)
    
    _cameraFocusState.pos = _p(0, 0)
    _cameraFocusState.height = 0

    if nil == duration or duration <= 0 then
        _battlefieldRenderLayer:SetLocalPos(_p(0, 0))
        _battlefieldRenderLayer:SetLocalScale(1)

        if nil ~= callback then callback() end

    else
        local unFocusMove = wolf.DoMoveTo:Create(duration / BattleMgrCur.GetBattleRatio(), _p(0, 0))
        local zoomOut = wolf.DoScaleTo:Create(duration / BattleMgrCur.GetBattleRatio(), 1)
        local spawn = wolf.DoSpawn:Create(unFocusMove, zoomOut)

        spawn:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            _randerLayerState.focusAction = nil
            if nil ~= callback then callback() end
        end)

        _randerLayerState.focusAction = spawn
        _battlefieldRenderLayer:RunAction(spawn)
    end

    if _randerLayerState.hideTerrain then
        _layerTerrain:RemoveAllAction()
        local light = wolf.DoTintTo:Create(BattleHelper.GetDoActionDuration(duration / 3), 255, 255, 255)
        _layerTerrain:RunAction(light)
    end

    for _, bg in pairs(_bgs) do
        bg:ChangeHeight(0, duration)
    end

    _randerLayerState.pos = _p(0, 0)
    _randerLayerState.hideTerrain = false
end

-------------------------------------------------------------

function BattleStage.ChangeCameraLocation()
    local sliderCameraX = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_ui_lb/Panel_controller/Slider_camera_x/Scroll")
    local sliderCameraY = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_ui_lb/Panel_controller/Slider_camera_y/Scroll")
    local sliderCameraZ = wolf.UnitUIMgr:GetUINode(_layoutMain, "Layout_ui_lb/Panel_controller/Slider_camera_z/Scroll")

    local x = sliderCameraX:GetCurScroll() - sliderCameraX:GetDataLength() / 2
    local y = sliderCameraY:GetCurScroll() - sliderCameraY:GetDataLength() / 2
    local z = sliderCameraZ:GetCurScroll() - sliderCameraZ:GetDataLength() / 2

    _camera:GetCCCamera():setPosition3D(cc.vec3(x, y, z))
    _camera:GetCCCamera():lookAt(cc.vec3(_camera.lookAt.x, 0, -_camera.lookAt.y))

    _camera.posCache = {}

    print("Camera: (" .. x .. ", " .. y .. ", " .. z .. ")")

    -------------------------------------------------------------

    for node, whole in pairs(_nodesInSky) do
        if whole then
            node:Refresh()
        end
    end
    for node, whole in pairs(_nodesOnGround) do
        if whole then
            node:Refresh()
        end
    end
    for node, whole in pairs(_nodesInUnitLayer) do
        if whole then
            node:Refresh()
        end
    end
end
