BattleHelper = BattleHelper or {}

local _tableInsert = table.insert
local _tableSort = table.sort
local _mathFloor = math.floor
local _mathCeil = math.ceil
local _mathRandom = math.random
local _mathAtan2 = math.atan2
local _mathPi = math.pi

function BattleHelper.Start()
    if BattleHelper.started then return end

    BattleHelper.isDoActionUsingUpdateTimer = HighWolfVer("1.0.16")

    BattleHelper.started = true
end

function BattleHelper.End()
    if not BattleHelper.started then return end

    BattleHelper.isDoActionUsingUpdateTimer = nil

    BattleHelper.started = false
end

function BattleHelper.IsStarted()
    return BattleHelper.started
end

function BattleHelper.CreateNodeByConfig(info, autoPlay, side, targetLoc, onInfoEventFunc, onInfoEventFuncParams, callback, ...)
    if nil == autoPlay then autoPlay = true end

    local node = BattleCls.CBattlefieldDisplay.new()

    if "action" == info.type then
        local action = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.ACTION)
        action:SetFileInfo(info["file"])
        action:SetAction(info["res"])
        node:Init(action)
        if info.name then
            node:SetName(info.name)
        elseif ConstantConfig.isDebug then
            node:SetName(info["file"] .. "|" .. info["res"])
        end
        if nil ~= info.keepUpdateTimer then
            node:SetUpdateTimerKeeping(info.keepUpdateTimer)
        end
    
    elseif "dragonBones" == info.type then
        local dragonBones = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
        dragonBones:SetFileInfo(info["file"])
        dragonBones:SetDragonBones(info["res"])
        node:Init(dragonBones)
        if info.name then
            node:SetName(info.name)
        elseif ConstantConfig.isDebug then
            node:SetName(info["file"] .. "|" .. info["res"])
        end

        if true ~= autoPlay then
            dragonBones:Stop()
            dragonBones:Hide()
        end
    
    elseif "none" == info.type then
        node:Init(nil, info.name)
    end

    -----------------------------------
    node.info = info
    -----------------------------------
    node.sideParam = side
    node.targetLocParam = targetLoc
    -----------------------------------
    
    if nil ~= info["pos"] then
        info["pos"].side = info.side
        local pos = BattleHelper.GetPosByConfig(info["pos"], side, targetLoc)
        assert(nil ~= pos)
        node:SetPosSandbox(pos)
    end

    if nil ~= info["height"] then
        node:SetHeight(info["height"])
    end

    if nil ~= info["scale"] then
        if "number" == type(info["scale"]) then
            node:SetScaleSandbox(info["scale"] / (ResScaleTable[info["file"]] or 1))
        elseif "table" == type(info["scale"]) and info["scale"].x and info["scale"].y then
            node:SetScaleSandbox(cc.p(
                info["scale"].x / (ResScaleTable[info["file"]] or 1),
                info["scale"].y / (ResScaleTable[info["file"]] or 1)))
        end
    else
        node:SetScaleSandbox(1 / (ResScaleTable[info["file"]] or 1))
    end

    if nil ~= info["rotate"] then
        info["rotate"].side = info.side
        local rotate = BattleHelper.GetRotateByConfig(info["rotate"], side, targetLoc)
        assert(nil ~= rotate)
        node:GetNodeBattlefield():SetLocalRotate(rotate)
    end

    if nil ~= info["sortLevel"] then
        node:SetSortLevel(info["sortLevel"])
    end

    if nil ~= info["color"] then
        node:SetColor(info["color"])
    end

    if nil ~= side then
        local scale = node:GetScaleSandbox()
        if BattleConstants.Side.ATT == side then
            if true == info.attFlipX then
                scale.x = -scale.x
            end
            if true == info.attFlipY then
                scale.y = -scale.y
            end
        else
            if true == info.defFlipX then
                scale.x = -scale.x
            end
            if true == info.defFlipY then
                scale.y = -scale.y
            end
        end
        node:SetScaleSandbox(scale)
    end

    if true == autoPlay then
        BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, onInfoEventFuncParams, callback, ...)
    end

    if info.timer then
        node:GetNodeBattlefield():SetUpdateTimer(tonumber(info.timer))
    end

    return node
end

function BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, onInfoEventFuncParams, callback, ...)
    local function DoPlay(callback)
        if "none" ~= node.info.type then
            node:GetNodeBattlefield():Show()
            node:GetNodeBattlefield():Play()
    
            if nil ~= node.info.showDuration and node.info.showDuration > 0 then
                node:SetAlpha(0)
                node:FadeIn(node.info.showDuration)
            end
    
            if nil ~= node.info.hideDelay or (nil ~= node.info.hideDuration and node.info.hideDuration > 0) then
                DelayCallMgr.DelayCall(function()
                    if node.info.hideDuration and node.info.hideDuration > 0 then
                        node:FadeOut(node.info.hideDuration, callback)
                    else
                        node:Hide()
                        if nil ~= callback then callback() end
                    end
                end, node.info.hideDelay or 0)
            else
                if "action" == node.info.type then
                    if nil ~= callback then
                        node:GetNodeBattlefield():AddEventLua(Evt.Evt_Core_Action_Over, callback)
                    end
                    node:GetNodeBattlefield():Play()
                elseif "dragonBones" == node.info.type and true ~= node.info.stay then
                    if nil ~= callback then
                        node:GetNodeBattlefield():AddEventLua(Evt.Evt_Core_DB_COMPLETE, callback)
                    end
                    node:GetNodeBattlefield():Play()
                end
            end
        
        else
            if nil ~= callback then callback() end
        end
    end

    local function RunEvents(callback)
        if nil ~= node.info.events and nil ~= onInfoEventFunc then
            BattleHelper.RunEventsByConfig(node, node.info.events, onInfoEventFunc, onInfoEventFuncParams, callback)
        else
            if nil ~= callback then callback() end
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast({DoPlay}, {RunEvents})

    if nil ~= node.info.operations then
        BattleHelper.RunOperationsByConfig(node, node.info.operations)
    end

    if nil ~= node.info.moves then
        BattleHelper.DoMovesByConfig(node, node.info.moves)
    end

    if nil ~= node.info.fades then
        BattleHelper.DoFadesByConfig(node, node.info.moves)
    end

    local args = {...}    
    funcChain:Run(function()
        if nil ~= callback then
            callback(node, unpack(args))
        end
    end)
end

-- function BattleHelper.PlayNodeCreatedByConfig(node, onInfoEventFunc, onInfoEventFuncParams, callback, ...)
--     local args = {...}

--     local function OnPlayFinished()
--         if nil ~= callback then
--             callback(node, unpack(args))
--         end
--     end

--     if "none" ~= node.info.type then
--         node:GetNodeBattlefield():Show()
--         node:GetNodeBattlefield():Play()

--         if nil ~= node.info.showDuration and node.info.showDuration > 0 then
--             node:SetAlpha(0)
--             node:FadeIn(node.info.showDuration)
--         end

--         if nil ~= node.info.hideDelay or (nil ~= node.info.hideDuration and node.info.hideDuration > 0) then
--             DelayCallMgr.DelayCall(function()
--                 if node.info.hideDuration and node.info.hideDuration > 0 then
--                     node:FadeOut(node.info.hideDuration, OnPlayFinished)
--                 else
--                     node:Hide()
--                     OnPlayFinished()
--                 end
--             end, node.info.hideDelay or 0)
--         else
--             if "action" == node.info.type then
--                 node:GetNodeBattlefield():AddEventLua(Evt.Evt_Core_Action_Over, OnPlayFinished)
--                 node:GetNodeBattlefield():Play()
--             elseif "dragonBones" == node.info.type and true ~= node.info.stay then
--                 node:GetNodeBattlefield():AddEventLua(Evt.Evt_Core_DB_COMPLETE, OnPlayFinished)
--                 node:GetNodeBattlefield():Play()
--             end
--         end
    
--     else
--         OnPlayFinished()
--     end

--     if nil ~= node.info.operations then
--         BattleHelper.RunOperationsByConfig(node, node.info.operations)
--     end

--     if nil ~= node.info.moves then
--         BattleHelper.DoMovesByConfig(node, node.info.moves)
--     end

--     if nil ~= node.info.events and nil ~= onInfoEventFunc then
--         BattleHelper.RunEventsByConfig(node, node.info.events, onInfoEventFunc, onInfoEventFuncParams)
--     end
-- end

function BattleHelper.RunOperationsByConfig(node, operations)
    local delay
    for _, op in pairs(operations or {}) do
        delay = op.delay or 0

        if nil ~= node[op.type] and "function" == type(node[op.type]) then
            DelayCallMgr.DelayCall(node[op.type], delay, op)
        elseif "shakeScreen" == op.type then
                DelayCallMgr.DelayCall(BattleStage.ShakeScreen, delay, op.amplitude)
        elseif "shakeHeight" == op.type then
            DelayCallMgr.DelayCall(function()
                node:StopChangeHeight()
                node:SetHeight(op.height)
                node:ChangeHeight(0, op.duration, function() node:SetHeight(0) end)
            end, delay)
        elseif "moveHeight" == op.type then
            DelayCallMgr.DelayCall(function()
                node:ChangeHeight(op.height, op.duration, op.ease, op.easeParams)
            end, delay)
        elseif "focus" == op.type then
            DelayCallMgr.DelayCall(function()
                BattleStage.FocusCamera(node:GetWorldPosSandbox(), op.height, op.scale, op.duration or 0.2,
                op.screenOffsetRatio, operations.hideTerrain or false)
            end, delay)
        elseif "unfocus" == op.type then
            DelayCallMgr.DelayCall(BattleStage.UnFocusCamera, delay, op.duration or 0.2)
        elseif "sound" == op.type then
            DelayCallMgr.DelayCall(AudioMgr.PlaySound, delay, op.file, false, true)
        elseif "shader" == op.type then
            DelayCallMgr.DelayCall(function()
                node:ChangeShader(op.shaderType, op.shaderParmas, op.duration, op.reverse, op.keep)
            end, delay)
        elseif "playBlood" == op.type and nil ~= BattleMgrCur.ui.PlayBlood then
            DelayCallMgr.DelayCall(BattleMgrCur.ui.PlayBlood, delay)
        elseif "playFrozen" == op.type and nil ~= BattleMgrCur.ui.PlayFrozen then
            DelayCallMgr.DelayCall(BattleMgrCur.ui.PlayFrozen, delay, op.duration)
        elseif "playDarkness" == op.type and nil ~= BattleMgrCur.ui.PlayDarkness then
            DelayCallMgr.DelayCall(BattleMgrCur.ui.PlayDarkness, delay, op.duration)
        end
    end
end

-- the node must be created by BattleHelper.PlayNodeCreatedByConfig()
function BattleHelper.DoMovesByConfig(node, moves)
    local function MoveOnce(moveInfo, callback)
        moveInfo.side = moveInfo.side or node.info.side
        if nil ~= moveInfo.side and moveInfo.side ~= node.sideParam then
            if nil ~= callback then callback() end
        end
        moveInfo.pos.side = moveInfo.side
        local targetPos = BattleHelper.GetPosByConfig(moveInfo.pos, node.sideParam, node.targetLocParam or BattleConstants.TROOP_LOC_NONE)
        assert(nil ~= targetPos)
        if "by" == moveInfo.type then
            targetPos = cc.pAdd(node:GetPosSandbox(), targetPos)
        end
    
        local function DoMoveOnce()
            local duration
            if moveInfo.speed then
                duration = cc.pGetLength(targetPos, node:GetPosSandbox()) / moveInfo.speed
            else
                duration = moveInfo.duration or 0.2
            end
    
            node:MoveInSandbox(targetPos, duration, moveInfo.ease, moveInfo.easeParams, callback)
        end
    
        DelayCallMgr.DelayCall(DoMoveOnce, moveInfo.delay or 0)
    end
    
    local funcChain = FuncChainMgr.GetFuncChain()
    for i, moveInfo in pairs(moves or {}) do
        funcChain:PushFunc(MoveOnce, moveInfo)
    end
    funcChain:Run(callback)
end

function BattleHelper.DoFadesByConfig( node, fades )
        local function DoFadeOnce( fadeInfo,callback )
            local duration = fadeInfo.duration
            if fadeInfo.type == "in" then
                node:FadeIn(duration,callback)
            else
                node:FadeOut(duration,callback)
            end
        end
        local funcChain = FuncChainMgr.GetFuncChain()
        for i, fadeInfo in pairs(fades or {}) do
            funcChain:PushFunc(DoFadeOnce, fadeInfo)
        end
        funcChain:Run(callback)
end

function BattleHelper.RunEventsByConfig(node, events, onInfoEventFunc, onInfoEventFuncParams, callback)
    if #events <= 0 then
        if nil ~= callback then callback() end
    else
        if nil == onInfoEventFuncParams then onInfoEventFuncParams = {} end
        onInfoEventFuncParams["sender"] = node

        local funcs = {}
        for _, evt in pairs(events) do
            local params
            local function func(callback)
                if nil ~= evt.params then
                    params = table.copy(onInfoEventFuncParams)
                    for k, v in pairs(evt.params) do
                        params[k] = v
                    end
                else
                    params = onInfoEventFuncParams
                end
                DelayCallMgr.DelayCall(onInfoEventFunc, evt.delay or 0, evt.name, params, callback)
            end
            _tableInsert(funcs, {func})
        end
        
        local funcChain = FuncChainMgr.GetFuncChain()
        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    end
end

function BattleHelper.GetPosByConfig(posInfo, side, targetLoc)
    local targetPos

    if nil ~= posInfo.x and nil ~= posInfo.y then
        targetPos = {}
        if "number" == type(posInfo.x) then
            targetPos.x = posInfo.x
        elseif "table" == type(posInfo.x) then
            targetPos.x = _mathRandom(posInfo.x[1], posInfo.x[2])
        end
        if "number" == type(posInfo.y) then
            targetPos.y = posInfo.y
        elseif "table" == type(posInfo.y) then
            targetPos.y = _mathRandom(posInfo.y[1], posInfo.y[2])
        end

        if nil == posInfo.side and BattleConstants.Side.DEF == side then
            targetPos.y = - targetPos.y
        end

    elseif nil ~= posInfo.loc then
        if "target" == posInfo.loc and nil ~= targetLoc and BattleConstants.TROOP_LOC_NONE ~= targetLoc then
           targetPos = BattleConfig.GetTroopPos(targetLoc)
        elseif "number" == type(posInfo.loc) then
            local loc = BattleConfig.ConverMiniLoc2Loc(posInfo.loc)
            if nil == posInfo.side and BattleConstants.Side.DEF == side then
                if loc > BattleConfig.DEF_OFFSET then loc = loc - BattleConfig.DEF_OFFSET
                else loc = loc + BattleConfig.DEF_OFFSET end
            end 
            targetPos = BattleConfig.GetTroopPos(loc)
        end

        if nil ~= posInfo.x then
            targetPos.x = posInfo.x
        end
        if nil ~= posInfo.y then
            if nil == posInfo.side and BattleConstants.Side.DEF == side then
                targetPos.y = - posInfo.y
            else
                targetPos.y = posInfo.y
            end
        end
    end
    
    if nil == targetPos then
        targetPos = cc.p(0, 0)
    end

    if nil ~= posInfo.delta then
        local targetPosDelta = cc.p(posInfo.delta)
        if nil == posInfo.side and BattleConstants.Side.DEF == side then
            targetPosDelta.y = - targetPosDelta.y
        end
        targetPos = cc.pAdd(targetPos, targetPosDelta)
    end

    return targetPos
end

function BattleHelper.GetRotateByConfig(rotateInfo, side, targetLoc)
    local targetRotate
    
    if nil ~= rotateInfo.rotate then
        targetRotate = rotateInfo.rotate

    elseif nil ~= rotateInfo.from and nil ~= rotateInfo.to then
        rotateInfo.from.pos.side = rotateInfo.side
        rotateInfo.to.pos.side = rotateInfo.side
        local from = BattleStage.CalcPosPerspective(BattleHelper.GetPosByConfig(rotateInfo.from.pos, side, targetLoc), rotateInfo.from.height or 0)
        local to = BattleStage.CalcPosPerspective(BattleHelper.GetPosByConfig(rotateInfo.to.pos, side, targetLoc), rotateInfo.from.height or 0)
        targetRotate = - _mathAtan2(to.y - from.y, to.x - from.x) / _mathPi * 180

        if nil ~= rotateInfo.delta then
            targetRotate = targetRotate + rotateInfo.delta
        end
    elseif rotateInfo[side] then
        targetRotate = rotateInfo[side].rotate
    end

    return targetRotate
end

--------------------------------------------------------------

local function _CompNodeByY(node1, node2)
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

    local pos1 = node1.sortPos or node1:GetLocalPos()
    local pos2 = node2.sortPos or node2:GetLocalPos()

    if pos1.y == pos2.y then
        if pos1.x == pos2.x then
            if nil ~= node1.sortLevel and nil ~= node2.sortLevel then
                if node1.sortLevel ~= node2.sortLevel then
                    return node1.sortLevel > node2.sortLevel
                else
                    return false
                end
            else
                return false
            end 
        else
            return pos1.x > pos2.x
        end
    else
        return pos1.y > pos2.y
    end
end

-- handle nodes' orders
function BattleHelper.SortChildrenByPerspectiveVarChildLayer(node, childrenToSort, sortFunc)
    if nil == sortFunc then sortFunc = _CompNodeByY end

    if nil == childrenToSort then
        local numChild = node:GetChildNum()
        local children = {}
        for i = 0, numChild - 1 do
            _tableInsert(children, node:GetChildAt(i))
        end

        _tableSort(children, sortFunc)

        for _, child in ipairs(children) do
            node:AddChild(child)
        end

    else
        for _, child in pairs(childrenToSort) do
            child.parentBeforeSort = node
            child:LeaveParent()
        end
        for _, child in pairs(childrenToSort) do
            local i = 0
            local j = node:GetChildNum() - 1
            local m = _mathFloor((i + j) / 2)
            while i <= j do
                if not sortFunc(child, node:GetChildAt(m)) then
                    i = m + 1
                else
                    j = m - 1
                end
                m = _mathFloor((i + j) / 2)
            end

            node:AddChildAt(child, i)
        end
    end
end

-- handle nodes' orders
function BattleHelper.SortChildrenByPerspectiveVarRenderLayer(node, children, sortFunc)
    if nil == sortFunc then sortFunc = _CompNodeByY end

    local numChild
    
    if nil ~= children then
        numChild = #children
    elseif nil ~= node then
        numChild = node:GetChildNum()
        children = {}
        for i = 0, numChild - 1 do
            _tableInsert(children, node:GetChildAt(i))
        end
    else
        return
    end

    _tableSort(children, sortFunc)

    for i = 1, numChild do
        children[i]:SetRenderLayer(i)
    end
end

function BattleHelper.IsLocalWorldBattleType(batttleType)
    return  BattleConstants.BattleType.World == batttleType or
            BattleConstants.BattleType.WorldMacro == batttleType or
            BattleConstants.BattleType.WorldDuel == batttleType
end

function BattleHelper.IsCrossWorldBattleType(batttleType)
    return  BattleConstants.BattleType.CrossWorld == batttleType or
            BattleConstants.BattleType.CrossWorldMacro == batttleType or
            BattleConstants.BattleType.CrossWorldDuel == batttleType
end

function BattleHelper.IsCrossExpeditionWorldBattleType(batttleType)
    return  BattleConstants.BattleType.CrossExpeditionWorld == batttleType or
            BattleConstants.BattleType.CrossExpeditionWorldMacro == batttleType or
            BattleConstants.BattleType.CrossExpeditionWorldDuel == batttleType
end

function BattleHelper.IsCrossArenaBattleType(batttleType)
    return  BattleConstants.BattleType.CrossArena == batttleType or
            BattleConstants.BattleType.CrossArenaReplay == batttleType
end

function BattleHelper.IsColiseumBattleType(batttleType)
    return BattleConstants.BattleType.ColiseumBattle == batttleType
end

function BattleHelper.IsMacroBattleType(batttleType)
    return  BattleConstants.BattleType.WorldMacro == batttleType or
            BattleConstants.BattleType.PreWarMacro == batttleType or
            BattleConstants.BattleType.CrossWorldMacro == batttleType or
            BattleConstants.BattleType.CrossExpeditionWorldMacro == batttleType or
            BattleConstants.BattleType.CrossConfrontationWorldMacro == batttleType or
            BattleConstants.BattleType.AllStarGameWorldMacro == batttleType
end

function BattleHelper.IsConfrontationBattleType(batttleType)
    return  BattleConstants.BattleType.CrossConfrontationWorld == batttleType or
            BattleConstants.BattleType.CrossConfrontationWorldMacro == batttleType or
            BattleConstants.BattleType.CrossConfrontationWorldDuel == batttleType
end

function BattleHelper.IsAllStarGameBattleType(batttleType)
    return  BattleConstants.BattleType.AllStarGameWorld == batttleType or
            BattleConstants.BattleType.AllStarGameWorldMacro == batttleType or
            BattleConstants.BattleType.AllStarGameWorldDuel == batttleType
end

function BattleHelper.ConvertSkill(skillId)
    local function ConvertSkill(skillId)
        for _, pair in pairs(Config.GetData("skill_evolution")) do
            if tonumber(pair.new_skill_id) == skillId then
                return true, tonumber(pair.skill_id)
            end
        end
        return false, skillId
    end

    local converted, skillId = ConvertSkill(skillId)
    while(converted) do
        converted, skillId = ConvertSkill(skillId)
    end

    if 8 == math.mod(skillId, 10) then -- awake
        skillId = skillId - 7
    end

    return skillId
end

function BattleHelper.GetSkillInfo(skillType, skillId, troopType, ...)
    if  BattleConstants.SkillType.ORDINARY == skillType then
        return SkillEffectTable.skill[skillId] or SkillEffectTable.attack[troopType] or {}
    elseif BattleConstants.SkillType.ULTIMATE == skillType then
        return SkillEffectTable.skill[skillId] or {}
    elseif BattleConstants.SkillType.CHARIOT == skillType then
        return SkillEffectTable.skill[skillId] or {}
    elseif BattleConstants.SkillType.EIGHT_DIAGRAMS == skillType then
        return SkillEffectTable.eightDiagrams
    elseif BattleConstants.SkillType.SOLO == skillType then
        return SkillEffectTable[BattleConstants.SkillType.SOLO] or {}
    elseif BattleConstants.SkillType.TRIGGER == skillType then
        return SkillEffectTable.skill[skillId] or SkillEffectTable[BattleConstants.SkillType.TRIGGER] or {}
    elseif BattleConstants.SkillType.ATTACK == skillType then
        return SkillEffectTable.attack[troopType] or {}
    elseif BattleConstants.SkillType.HIT_BACK == skillType then
        return SkillEffectTable.attack[troopType] or {}
    else
        return {}
    end
end

function BattleHelper.IsTreasureTriggerSkill(skillId)
    return skillId >= 5000 and skillId < 5116
end

function BattleHelper.IsSuitTriggerSkill(skillId)
    return skillId >= 7000 and skillId < 7999
end

function BattleHelper.GetSuitTriggerSkillLv(skillId)
    return skillId % 10 + 1
end

function BattleHelper.GetDelayForTroop(loc, delays, sequence)
    local miniLoc = BattleConfig.ConverLoc2MiniLoc(loc)

    if BattleConstants.TroopSequence.RANDOM == sequence then
        return _mathRandom(delays[1], delays[2])
    elseif BattleConstants.TroopSequence.SYNC == sequence then
        return delays[1]
    elseif BattleConstants.TroopSequence.FRONT_TO_BACK == sequence then
        return delays[BattleConfig.GetRowOfMiniLoc(miniLoc)]
    elseif BattleConstants.TroopSequence.BACK_TO_FRONT == sequence then
        return delays[BattleConfig.ROW_COUNT_MINI - BattleConfig.GetRowOfMiniLoc(miniLoc) + 1]
    elseif BattleConstants.TroopSequence.LEFT_TO_RIGHT == sequence then
        return delays[BattleConfig.GetColumnOfMiniLoc(miniLoc)]
    elseif BattleConstants.TroopSequence.RIGHT_TO_LEFT == sequence then
        return delays[BattleConfig.COLUMN_COUNT_MINI - BattleConfig.GetColumnOfMiniLoc(miniLoc) + 1]
    elseif BattleConstants.TroopSequence.COLOMN_CW == sequence then
        if miniLoc <= BattleConfig.DEF_OFFSET_MINI then
            return BattleHelper.GetDelayForTroop(loc, delays, BattleConstants.TroopSequence.RIGHT_TO_LEFT)
        else
            return BattleHelper.GetDelayForTroop(loc, delays, BattleConstants.TroopSequence.LEFT_TO_RIGHT)
        end
    elseif BattleConstants.TroopSequence.COLOMN_CCW == sequence then
        if miniLoc <= BattleConfig.DEF_OFFSET_MINI then
            return BattleHelper.GetDelayForTroop(loc, delays, BattleConstants.TroopSequence.LEFT_TO_RIGHT)
        else
            return BattleHelper.GetDelayForTroop(loc, delays, BattleConstants.TroopSequence.RIGHT_TO_LEFT)
        end
    elseif BattleConstants.TroopSequence.FIXED == sequence then
        if miniLoc <= BattleConfig.DEF_OFFSET_MINI then
            return delays[miniLoc]
        else
            if nil ~= delays[miniLoc] then
                return delays[miniLoc]
            else
                return delays[miniLoc - BattleConfig.DEF_OFFSET_MINI]
            end
        end
    end
end

function BattleHelper.CalcEnemyTargetLoc(targetSelectType, enemyLocs)
    if #enemyLocs <= 0 then return BattleConstants.TROOP_LOC_NONE end

    if BattleConstants.SkillTargetType.SINGLE == targetSelectType then
        assert(1 == #enemyLocs)
        return enemyLocs[1]
    end
    
    if BattleConstants.SkillTargetType.ROW == targetSelectType then
        return _mathFloor((enemyLocs[1] - 1) / BattleConfig.COLUMN_COUNT) * BattleConfig.COLUMN_COUNT + _mathCeil(BattleConfig.COLUMN_COUNT / 2)
    end

    return BattleConstants.TROOP_LOC_NONE
end

function BattleHelper.CalcEnemyTargetPos(targetSelectType, enemyLocs)
    if #enemyLocs <= 0 then return cc.p(0, 0) end

    if BattleConstants.SkillTargetType.SINGLE == targetSelectType then
        assert(1 == #enemyLocs)
        return BattleConfig.GetTroopPos(enemyLocs[1])
    end
    
    if BattleConstants.SkillTargetType.ROW == targetSelectType then
        return BattleConfig.GetTroopPos(_mathFloor((enemyLocs[1] - 1) / BattleConfig.COLUMN_COUNT) * BattleConfig.COLUMN_COUNT + _mathCeil(BattleConfig.COLUMN_COUNT / 2))
    end

    if BattleConstants.SkillTargetType.ALL == targetSelectType then
        local pos = cc.p(0, 0)
        if BattleConstants.Side.ATT == BattleConfig.GetSide(enemyLocs[1]) then
            pos.y = (BattleConfig.GetTroopPos(1).y + BattleConfig.GetTroopPos(BattleConfig.COLUMN_COUNT + 1).y) / 2
        elseif BattleConstants.Side.DEF == BattleConfig.GetSide(enemyLocs[1]) then
            pos.y = (BattleConfig.GetTroopPos(1 + BattleConfig.DEF_OFFSET).y + BattleConfig.GetTroopPos(BattleConfig.COLUMN_COUNT + 1 + BattleConfig.DEF_OFFSET).y) / 2
        end

        return pos
    end

    if BattleConstants.SkillTargetType.RANDOM == targetSelectType then
        return cc.p(0, 0)
    end

    if BattleConstants.SkillTargetType.SELF == targetSelectType then
        return cc.p(0, 0)
    end
end

----------------------------------------------------------------

-- print string or table with timestamp
function BattleHelper.Trace(msg, tableInfo, level)
    if not ConstantConfig.enableLog then return end
    --
    level = level or BattleConstants.LogLevel.INFO
    if level < BattleConstants.LogLevel.DEBUG then return end

    local function TraceTable(table, layer)
        local space = ""
        for i = 1, layer do
            space = space .. "  ."
        end
        for k, v in pairs(table) do
            if "class" ~= k then
                if "table" ~= type(v) then
                    print(space .. "[" .. k .. "]: " .. tostring(v))
                end
            end
        end
        for k, v in pairs(table) do
            if "class" ~= k then
                if "table" == type(v) then
                    print(space .. "[" .. k .. "]:")
                    TraceTable(v, layer + 1)
                end
            end
        end
    end
    if "table" == type(msg) then
        tableInfo = tableInfo or ""
        BattleHelper.Trace(tableInfo)
        TraceTable(msg, 0)
    else
        print("[Battle] " .. tostring(os.clock()) .. " F" .. BattleMgrCur.frame .. ": " .. msg)
    end
end

function BattleHelper.Assert(conditionFunc, msg, mode)
    if nil == mode then
        assert(conditionFunc(), msg)
    else
        if not conditionFunc() then
            local detail = "Assert Failed: " .. (msg or "") .. "\n" .. debug.traceback()
            BattleHelper.Trace(detail, nil, BattleConstants.LogLevel.WARNING)
            Utils.RemoteErrorLog(detail)

            if 1 == mode then
                BattleMgr.Quit()
            elseif 2 == mode then
                BattleMgr.Restart()
            end
        end
    end
end

-------------------------------------------------------------------

function BattleHelper.CreateEase(action, ease, easeParams)
    if nil == easeParams then easeParams = {} end

    if "DoEaseIn" == ease then
        action = wolf.DoEaseIn:Create(action, unpack(easeParams))
    elseif "DoEaseOut" == ease then
        action = wolf.DoEaseOut:Create(action, unpack(easeParams))
    elseif "DoEaseInOut" == ease then
        action = wolf.DoEaseInOut:Create(action, unpack(easeParams))
    elseif "DoEaseExponentialIn" == ease then
        action = wolf.DoEaseExponentialIn:Create(action, unpack(easeParams))
    elseif "DoEaseExponentialOut" == ease then
        action = wolf.DoEaseExponentialOut:Create(action, unpack(easeParams))
    elseif "DoEaseExponentialInOut" == ease then
        action = wolf.DoEaseExponentialInOut:Create(action, unpack(easeParams))
    elseif "DoEaseSineIn" == ease then
        action = wolf.DoEaseSineIn:Create(action, unpack(easeParams))
    elseif "DoEaseSineOut" == ease then
        action = wolf.DoEaseSineOut:Create(action, unpack(easeParams))
    elseif "DoEaseSineInOut" == ease then
        action = wolf.DoEaseSineInOut:Create(action, unpack(easeParams))
    elseif "DoEaseElasticIn" == ease then
        action = wolf.DoEaseElasticIn:Create(action, unpack(easeParams))
    elseif "DoEaseElasticOut" == ease then
        action = wolf.DoEaseElasticOut:Create(action, unpack(easeParams))
    elseif "DoEaseElasticInOut" == ease then
        action = wolf.DoEaseElasticInOut:Create(action, unpack(easeParams))
    elseif "DoEaseBounceIn" == ease then
        action = wolf.DoEaseBounceIn:Create(action, unpack(easeParams))
    elseif "DoEaseBounceOut" == ease then
        action = wolf.DoEaseBounceOut:Create(action, unpack(easeParams))
    elseif "DoEaseBounceInOut" == ease then
        action = wolf.DoEaseBounceInOut:Create(action, unpack(easeParams))
    elseif "DoEaseBackIn" == ease then
        action = wolf.DoEaseBackIn:Create(action, unpack(easeParams))
    elseif "DoEaseBackOut" == ease then
        action = wolf.DoEaseBackOut:Create(action, unpack(easeParams))
    elseif "DoEaseBackInOut" == ease then
        action = wolf.DoEaseBackInOut:Create(action, unpack(easeParams))
    end

    return action
end

function BattleHelper.GetDoActionDuration(duration)
    if not BattleHelper.isDoActionUsingUpdateTimer then
        duration = duration / BattleMgrCur.GetBattleRatio()
    end

    return duration
end