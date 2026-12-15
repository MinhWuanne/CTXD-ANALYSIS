BattleEffectResLoader = BattleEffectResLoader or {}

local _tableInsert = table.insert
local _tableIndexof = table.indexof
local _tableCopy = table.copy

local _preloadInfo = nil

local ResState = {}
ResState.NOT_LOADING = 0
ResState.LOADING = 1
ResState.LOADING_FINISHED = 2

local _onFrameLoadedListener = nil
local _onFrameDownloadedListener_ = nil
local _onDragonBonesLoadedListener = nil
local _onDragonBonesDownloadedListener_ = nil

function BattleEffectResLoader.Start()
    if BattleEffectResLoader.started then return end

    _preloadInfo = {}
    
    _preloadInfo["frame"]  = {}
    _onFrameLoadedListener = wolf.GameRoot:GetMgrEventNode():AddEventLuaMult(Evt.Evt_Core_Data_Frame_Finish, BattleEffectResLoader.OnFrameLoaded_)
    _onFrameDownloadedListener_ = wolf.GameRoot:GetMgrEventNode():AddEventLuaMult(Evt.Evt_Core_Data_Frame_Download, BattleEffectResLoader.OnFrameLoaded_)
    
    _preloadInfo["dragonBones"] = {}
    _onDragonBonesLoadedListener = wolf.GameRoot:GetMgrEventNode():AddEventLuaMult(Evt.Evt_Core_Data_DragonBones_Finish, BattleEffectResLoader.OnDragonBonesLoaded_)
    _onDragonBonesDownloadedListener_ = wolf.GameRoot:GetMgrEventNode():AddEventLuaMult(Evt.Evt_Core_Data_DragonBones_Download, BattleEffectResLoader.OnDragonBonesLoaded_)

    BattleEffectResLoader.started = true
end

function BattleEffectResLoader.End()
    if not BattleEffectResLoader.started then return end

    wolf.GameRoot:GetMgrEventNode():RemoveEventLuaMult(Evt.Evt_Core_Data_Frame_Finish, _onFrameLoadedListener)
    _onFrameLoadedListener = nil
    wolf.GameRoot:GetMgrEventNode():RemoveEventLuaMult(Evt.Evt_Core_Data_Frame_Download, _onFrameDownloadedListener_)
    _onFrameDownloadedListener_ = nil
    for file, info in pairs (_preloadInfo["frame"]) do
        wolf.FrameMgr:GetInstance():RemoveFileImage(file)
    end
    _preloadInfo["frame"] = nil

    wolf.GameRoot:GetMgrEventNode():RemoveEventLuaMult(Evt.Evt_Core_Data_DragonBones_Finish, _onDragonBonesLoadedListener)
    _onDragonBonesLoadedListener = nil
    wolf.GameRoot:GetMgrEventNode():RemoveEventLuaMult(Evt.Evt_Core_Data_DragonBones_Download, _onDragonBonesDownloadedListener_)
    _onDragonBonesDownloadedListener_ = nil
    for file, info in pairs (_preloadInfo["dragonBones"]) do
        wolf.DragonBonesMgr:GetInstance():RemoveFileImage(file)
    end
    _preloadInfo["dragonBones"] = nil

    _preloadInfo = nil

    BattleEffectResLoader.started = false
end

function BattleEffectResLoader.IsStarted()
    return BattleEffectResLoader.started
end

function BattleEffectResLoader.PreloadByEffectConfig(config, callback)
    if nil == next(config) then
        if nil ~= callback then callback() end
        return
    end

    local files = {}

    local preloads = {}
    local funcChain = FuncChainMgr.GetFuncChain()

    local function SearchFilePath(t)
        for _, info in pairs(t) do
            if "table" == type(info) then
                if "dragonBones" == info.type and false == _tableIndexof(files, info.file) then
                    _tableInsert(preloads, {function(callback)
                        BattleEffectResLoader.PreloadDragonBones(info.file, callback)
                    end})
                    _tableInsert(files, info.file)
                elseif "action" == info.type and false == _tableIndexof(files, info.file) then
                    _tableInsert(preloads, {function(callback)
                        BattleEffectResLoader.PreloadAction(info.file, nil, callback)
                    end})
                    _tableInsert(files, info.file)
                elseif "sound" == info.type and false == _tableIndexof(files, info.file) then
                    AudioMgr.preloadSound(info.file)
                    _tableInsert(files, info.file)
                else
                    SearchFilePath(info)
                end
            end
        end
    end

    SearchFilePath(config)

    funcChain:PushFuncsCallbackLast(unpack(preloads))
    funcChain:Run(callback)
end

function BattleEffectResLoader.FreeByEffectConfig(config)
    if nil == next(config) then
        return
    end

    local files = {}

    local function SearchFilePath(t)
        for _, info in pairs(t) do
            if "table" == type(info) then
                if "dragonBones" == info.type and false == _tableIndexof(files, info.file) then
                    BattleEffectResLoader.FreeDragonBones(info.file)
                    _tableInsert(files, info.file)
                elseif "action" == info.type and false == _tableIndexof(files, info.file) then
                    BattleEffectResLoader.FreeAction(info.file)
                    _tableInsert(files, info.file)
                else
                    SearchFilePath(info)
                end
            end
        end
    end

    SearchFilePath(config)
end

-------------------------------------------------------------------

function BattleEffectResLoader.PreloadFrame(file, callback)
    local info
    if nil == _preloadInfo["frame"][file] then
        _preloadInfo["frame"][file] = {
            state = ResState.NOT_LOADING,
            refCount = 0,
            callbacks = {}
        }
    end

    info = _preloadInfo["frame"][file]

    info.refCount = info.refCount + 1

    if ResState.LOADING_FINISHED == info.state then
        if nil ~= callback then callback() end
    
    else
        if nil ~= callback then
            _tableInsert(info.callbacks, callback)
        end

        if ResState.NOT_LOADING == info.state then
            info.state = ResState.LOADING
            wolf.FrameMgr:GetInstance():PreloadFile(file)
        end
    end
end

function BattleEffectResLoader.FreeFrame(file)
    if nil ~= _preloadInfo["frame"][file] then
        local info = _preloadInfo["frame"][file]

        if info.refCount > 0 then
            info.refCount = info.refCount - 1
        end
        if 0 == info.refCount then
            info.state = ResState.NOT_LOADING

            local callbacks = _tableCopy(info.callbacks)
            info.callbacks = {}
            for _, callback in pairs(callbacks) do
                callback()
            end

            if ResState.NOT_LOADING == info.state then
                wolf.FrameMgr:GetInstance():RemoveFileImage(file)
            end
        end
    
    else
        wolf.FrameMgr:GetInstance():RemoveFileImage(file)
    end
end

function BattleEffectResLoader.OnFrameLoaded_(event)
    local file = event:GetData_str()

    if nil ~= _preloadInfo["frame"][file] then
        local info = _preloadInfo["frame"][file]

        info.state = ResState.LOADING_FINISHED

        local callbacks = _tableCopy(info.callbacks)
        info.callbacks = {}
        for _, callback in pairs(callbacks) do
            callback()
        end
    end
end

-------------------------------------------------------------------

function BattleEffectResLoader.PreloadDragonBones(file, callback)
    local info
    if nil == _preloadInfo["dragonBones"][file] then
        _preloadInfo["dragonBones"][file] = {
            state = ResState.NOT_LOADING,
            refCount = 0,
            callbacks = {}
        }
    end

    info = _preloadInfo["dragonBones"][file]

    info.refCount = info.refCount + 1

    if ResState.LOADING_FINISHED == info.state then
        if nil ~= callback then callback() end
    
    else
        if nil ~= callback then
            _tableInsert(info.callbacks, callback)
        end

        if ResState.NOT_LOADING == info.state then
            info.state = ResState.LOADING
            wolf.DragonBonesMgr:GetInstance():PreloadFile(file)
        end
    end
end

function BattleEffectResLoader.FreeDragonBones(file)
    if nil ~= _preloadInfo["dragonBones"][file] then
        local info = _preloadInfo["dragonBones"][file]

        if info.refCount > 0 then
            info.refCount = info.refCount - 1
        end
        if 0 == info.refCount then
            if ResState.NOT_LOADING ~= info.state then
                wolf.DragonBonesMgr:GetInstance():RemoveFileImage(file)
            end

            local callbacks = _tableCopy(info.callbacks)
            info.callbacks = {}
            for _, callback in pairs(callbacks) do
                callback()
            end

            info.state = ResState.NOT_LOADING
        end
    
    else
        wolf.DragonBonesMgr:GetInstance():RemoveFileImage(file)
    end
end

function BattleEffectResLoader.OnDragonBonesLoaded_(event)
    local file = event:GetData_str()

    if nil ~= _preloadInfo["dragonBones"][file] then
        local info = _preloadInfo["dragonBones"][file]

        info.state = ResState.LOADING_FINISHED

        local callbacks = _tableCopy(info.callbacks)
        info.callbacks = {}
        for _, callback in pairs(callbacks) do
            callback()
        end
    end
end

-------------------------------------------------------------------

local heroSkillActionFrameFiles = {
    ["caoren"] = {
        [BattleConstants.Side.ATT] = "caoren_s1",
        [BattleConstants.Side.DEF] = "caoren_s5",
    },
    ["ganning"] = {
        [BattleConstants.Side.ATT] = "ganning_s1",
        [BattleConstants.Side.DEF] = "ganning_s5",
    },
    ["lvbu"] = {
        [BattleConstants.Side.ATT] = "lvbu_s1",
        [BattleConstants.Side.DEF] = "lvbu_s5",
    },
    ["menghuo"] = {
        [BattleConstants.Side.ATT] = "menghuo_s",
        [BattleConstants.Side.DEF] = "menghuo_s",
    },
    ["pangtong"] = {
        [BattleConstants.Side.ATT] = "pangtong_s1",
        [BattleConstants.Side.DEF] = "pangtong_s5",
    },
    ["zhangfei"] = {
        [BattleConstants.Side.ATT] = "zhangfei_s1",
        [BattleConstants.Side.DEF] = "zhangfei_s5",
    },
    ["sunjian"] = {
        [BattleConstants.Side.ATT] = "sunjian_s1",
        [BattleConstants.Side.DEF] = "sunjian_s5",
    },

    ["menghuosuanni"] = {
        [BattleConstants.Side.ATT] = "menghuosuanni_a",
        [BattleConstants.Side.DEF] = "menghuosuanni_a",
    },
    ["zixingjushou"] = {
        [BattleConstants.Side.ATT] = "zixingjushou_s1",
        [BattleConstants.Side.DEF] = "zixingjushou_s5",
    },
    ["hanxuezhanyang"] = {
        [BattleConstants.Side.ATT] = "hanxuezhanyang_s1",
        [BattleConstants.Side.DEF] = "hanxuezhanyang_s5",
    },
}

local heroAdditionalActionFrameFiles = {
    ["xuchu_evo"] = "xuchu",
    ["xiahouyuan_mount"] = "xiahouyuan"
}

local function GetActionTexturePaths(file, extraInfo)
    local i, j, actionName
    local frameFile

    i, j, actionName = string.find(file, "Data/Art/Action/role/soldier/(%a+).action")
    if nil ~= actionName then
        return {"Data/Art/Frame/role/soldier/" .. actionName .. ".plist"}
    end
    
    i, j, actionName = string.find(file, "Data/Art/Action/role/hero/(%a+).action")
    if nil ~= actionName then
        local frameFiles = {}

        if nil ~= heroSkillActionFrameFiles[actionName] then
            if BattleConstants.Side.ATT == extraInfo.side then
                _tableInsert(frameFiles, "Data/Art/Frame/role/hero/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.ATT] .. ".plist")
            elseif BattleConstants.Side.DEF == extraInfo.side then 
                _tableInsert(frameFiles, "Data/Art/Frame/role/hero/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.DEF] .. ".plist")
            elseif BattleConstants.Side.BOTH == extraInfo.side then
                _tableInsert(frameFiles, "Data/Art/Frame/role/hero/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.ATT] .. ".plist")
                _tableInsert(frameFiles, "Data/Art/Frame/role/hero/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.DEF] .. ".plist")
            end
        else
            _tableInsert(frameFiles, "Data/Art/Frame/role/hero/" .. (heroAdditionalActionFrameFiles[actionName] or actionName) .. ".plist")
        end

        return frameFiles
    end

    i, j, actionName = string.find(file, "Data/Art/Action/role/car/(%a+).action")
    if nil ~= actionName then
        local frameFiles = {}

        if nil ~= heroSkillActionFrameFiles[actionName] then
            if BattleConstants.Side.ATT == extraInfo.side then
                _tableInsert(frameFiles, "Data/Art/Frame/role/car/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.ATT] .. ".plist")
            elseif BattleConstants.Side.DEF == extraInfo.side then 
                _tableInsert(frameFiles, "Data/Art/Frame/role/car/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.DEF] .. ".plist")
            elseif BattleConstants.Side.BOTH == extraInfo.side then
                _tableInsert(frameFiles, "Data/Art/Frame/role/car/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.ATT] .. ".plist")
                _tableInsert(frameFiles, "Data/Art/Frame/role/car/" .. heroSkillActionFrameFiles[actionName][BattleConstants.Side.DEF] .. ".plist")
            end
        else
            _tableInsert(frameFiles, "Data/Art/Frame/role/car/" .. actionName .. ".plist")
        end

        return frameFiles
    end

    i, j, actionName = string.find(file, "Data/Art/Action/role/hero_world/(%a+).action")
    if nil ~= actionName then
        return {"Data/Art/Frame/role/hero_world/" .. actionName .. ".plist"}
    end

    return {}
end

function BattleEffectResLoader.PreloadAction(file, extraInfo, callback)
    wolf.ActionMgr:GetInstance():PreloadFile(file)

    local frameFiles = GetActionTexturePaths(file, extraInfo or {})
    if next(frameFiles) then
        local funcChain = FuncChainMgr.GetFuncChain()
        local funcs = {}
        for _, file in pairs(frameFiles) do
            _tableInsert(funcs, {BattleEffectResLoader.PreloadFrame, file})
        end
        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    else
        if nil ~= callback then callback() end
    end
end

function BattleEffectResLoader.FreeAction(file, extraInfo)
    local frameFiles = GetActionTexturePaths(file, extraInfo or {})
    for _, file in pairs(frameFiles) do
        BattleEffectResLoader.FreeFrame(file)
    end
end

