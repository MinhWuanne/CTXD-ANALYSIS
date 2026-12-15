BattleMgr = tableEx("BattleMgr", BattleMgr)

BattleMgrCur = {}

require "src.app.battle.BattleConstants"
require "src.app.battle.BattleHelper"
require "src.app.battle.BattleClasses"
require "src.app.battle.resManager.BattleEffectResLoader"
require "src.app.battle.config.BattleConfig"
require "src.app.battle.config.ResScaleTable"
require "src.app.battle.config.BuffEffectTable"
require "src.app.battle.config.SkillEffectTable"
require "src.app.battle.scheduler.action.ActFactory"
require "src.app.battle.scheduler.round.RoundFactory"
require "src.app.battle.actionPlayer.ActPlayerFactory"
require "src.app.battle.buffCmdPlayer.BuffCmdPlayerFactory"
require "src.app.battle.scheduler.BattleScheduler"
require "src.app.battle.display.BattleStage"
require "src.app.battle.display.textNode.BattleTextNodePool"
require "src.app.battle.ui.BattleUI"
require "src.app.battle.utils.delayCall.DelayCallMgr"
require "src.app.battle.utils.funcChain.FuncChainMgr"
require "src.app.battle.utils.Serializer"
require "src.app.battle.simulator.BattleSimMgr"

BattleMgr.replayFile = nil

function BattleMgr.Init()
    SkillEffectTable.Patch()
    BuffEffectTable.Patch()

    BattleMgr.ratio = BattleConfig.DEFAULT_RATIO
    BattleMgr.paused = false

    BattleMgr.configBackup = {}
    for k, v in pairs(BattleConfig) do
        BattleMgr.configBackup[k] = v
    end

    BattleMgr.preloadHeros = {}
    BattleMgr.preloadSoldiers = {}

    BattleMgr.BattleBuffsConfig = Config.GetDataWithId("troop_buff", "id")
    local tips = Config.GetData("tips")
    BattleMgr.SkillsConfig = {}
    for _, tip in pairs(tips) do
        if "200" == tip["type"] then
            BattleMgr.SkillsConfig[tip["item_id"]] = tip
        end
    end

    BattleMgr.extraInfo = {}

    BattleStage.Init()
    BattleScheduler.Init()

    BattleMgr.isIn = false
end

function BattleMgr.Free()
    BattleScheduler.Free()
    BattleStage.Free()

    BattleMgr.preloadHeros = nil
    BattleMgr.preloadSoldiers = nil

    BattleMgr.BattleBuffsConfig = nil
    BattleMgr.SkillsConfig = nil

    BattleMgr.extraInfo = nil

    BattleMgr.configBackup = nil
end

-- id: battleId or CityId
function BattleMgr.Start(id, battleSnapData, battleReplayRequestWithParams, battleType, restart)
    if BattleMgr.isIn then return end

    BattleMgr.isIn = true

    BattleMgrCur = BattleMgr

    BattleMgr.battleType = battleType
    
    BattleMgr.extraInfo.isRestartedBattle = restart or false

    BattleMgr.ResetBattleConfig_()
    if BattleHelper.IsMacroBattleType(BattleMgr.battleType) then
        BattleConfig.usingTroopPosesWorldMacro = true
        BattleConfig.InitTroopFormationScale(1.3)
    else
        BattleConfig.usingTroopPosesWorldMacro = false
        BattleConfig.InitTroopFormationScale(1)
    end

    BattleMgr.eventDispatcher = (require "src.app.battle.utils.EventDispatcher").new()
    BattleMgr.eventDispatcher:Init(BattleMgr)

    BattleMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/battle.layout")

    DelayCallMgr.Start()
    if not FuncChainMgr.IsStarted() then
        FuncChainMgr.Start()
    end

    if nil == BattleMgr.wolfNodePool then
        BattleMgr.wolfNodePool = BattleCls.CBattleWolfNodePool.new()
        BattleMgr.wolfNodePool:InitPool(BattleConstants.NodeType.NODE, 400)
        BattleMgr.wolfNodePool:InitPool(BattleConstants.NodeType.DRAGON_BONES, 20)
        BattleMgr.wolfNodePool:InitPool(BattleConstants.NodeType.ACTION, 200)
    end
    if not BattleHelper.IsStarted() then
        BattleHelper.Start()
    end
    if not BattleEffectResLoader.IsStarted() then
        BattleEffectResLoader.Start()
    end
    if not BattleTextNodePool.IsStarted() then
        BattleTextNodePool:Start()
    end

    local cameraParams
    if BattleHelper.IsMacroBattleType(BattleMgr.battleType) then
        cameraParams =
            {
                fieldOfView = 21,
                --pos = cc.vec3(1699 * 1.3, -1588 * 1.3, 1596 * 1.3),
                pos = cc.vec3(2443 * 1.3, -1930 * 1.3, 1900 * 1.3),
                rotate = 0,
                scaleBase = 0.7,
                scaleByDistance = true,
                scaleRatio = 0.0001,
                heightRatio = 0.8,
                lookAt = cc.p(0, 370)
            }
    else
        cameraParams =
            {   fieldOfView = 18,
                pos = cc.vec3(1041 * 1.1, -774 * 1.1, 1511 * 1.1),
                rotate = 0,
                scaleBase = 1,
                scaleByDistance = false,
                scaleRatio = 0.0005,
                heightRatio = 0.6,
                lookAt = cc.p(-50, -50)
            }
    end

    BattleStage.Start(BattleMgr.layout, cameraParams, BattleMgr.battleType)

    BattleUI.Start(BattleMgr.layout, BattleMgr.battleType)
    BattleMgr.ui = BattleUI

    BattleMgr.troopMgr = BattleCls.CTroopMgr.new()
    BattleMgr.troopMgr:Start(BattleMgr.battleType)

    BattleMgr.paused = false
    BattleMgrCur.SetBattleRatio(BattleConfig.DEFAULT_RATIO)

    BattleMgr.frame = 0

    if BattleMgr.replayFile then
        BattleMgr.PlayerReplayFile(BattleMgr.replayFile)
    elseif nil ~= battleSnapData then
        BattleMgr.PlayBattle(battleSnapData)
    elseif nil ~= id then
        BattleMgr.WatchBattle(id)
    elseif nil ~= battleReplayRequestWithParams then
        BattleMgr.PlayReplay(battleReplayRequestWithParams)
    elseif BattleConstants.BattleType.Sim == BattleMgr.battleType then
        DelayCallMgr.DelayCall(function() PageMgr.OpenMgr("BattleSimMgr") end, DelayCallMgr.NEXT_FRAME)
    end

    if BattleConstants.BattleType.Story ~= BattleMgr.battleType then
        if  BattleHelper.IsLocalWorldBattleType(BattleMgr.battleType) or
            BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
            BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
        then
            ChatMgr.AddToView(BattleMgr.layout, 6, ChatMode.NORMAL, 200)
        elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
            ChatMgr.AddToView(BattleMgr.layout, 6, ChatMode.ALL_STAR_GAME, 200)
        else
            ChatMgr.AddToView(BattleMgr.layout, 6, ChatMode.BATTLE, 200)
        end
    end

    if BattleConstants.BattleType.WorldMacro == BattleMgr.battleType then
        MessageInfo.ClearAllBlueImage()
        MessageInfo.ReSetBlueRootParent(BattleMgr.layout)
    end

    if BattleConstants.BattleType.CrossArena == BattleMgr.battleType or
       BattleConstants.BattleType.CrossArenaReplay == BattleMgr.battleType
    then
        CrossShot.Show()
    end

    BattleMgr.fixPushMessageNetSeqs = {}

    BattleMgr.net = true

    BattleMgr.luaError = nil 

    AppUser.AddUpdate("BattleMgr", BattleMgr.Update)

    BattleMgr.CollectGarbage()

    if 3 == DEBUG_MODE_CC then
        local move = wolf.DoMoveBy:Create(2, cc.p(0, 800))
        local moveBack = move:Reverse()
        local sequence = wolf.DoSequence:Create(move, moveBack)
        local reqpeat = wolf.DoRepeatForever:Create(sequence)

        local m = 100
        local n = 100
        for i = 1, m do
            for j = 1, m do
                local avatar = BattleCls.CBattlefieldDisplay.new()
                local node = display.newAction()
                node:SetFileInfo("Data/Art/Action/role/soldier/daodunbing.action")
                node:SetAction("idle_1")
                node:Play()
                avatar:Init(node)
                avatar:SetPosSandbox(cc.p((i - m / 2) * 40, (j - n / 2) * 40))
                BattleStage.AddNodeToUnitLayer(avatar, true)

                avatar:RunAction(reqpeat:Clone(), {BattleConstants.WolfActionType.POS})
            end
        end

        wolf.DoActionMgr:GetInstance():RemoveAction(reqpeat)
    end
end

function BattleMgr.Over()
    if not BattleMgr.isIn then return end

    PageMgr.CloseStackMgr("BattleSimMgr")

    BattleMgr.isIn = false

    BattleMgr.quiting = false

    AppUser.RemoveUpdate("BattleMgr")

    if nil ~= BattleScheduler.battle and not BattleScheduler.battle:IsReplay() then
        local requset = "stopWatchBattle"
        if BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
            requset = "cross@" .. requset
        elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
            requset = "yz@" .. requset
        elseif BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
            requset = "arena@" .. requset
        elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
            requset = "coliseum@" .. requset
        elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
            requset = "ovo@" .. requset
        elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
            requset = "qmx@" .. requset
        end
        Network.Send_C(requset, {["battleId"] = BattleScheduler.battle.battleId})
    end

    if BattleScheduler.storyShowing then
        StoryMgr.Close()
        BattleScheduler.storyShowing = false
    end

    if BattleScheduler.guiding then
        GuideMgr.CheckClose()
        BattleScheduler.guiding = false
    end

    if  BattleConstants.BattleType.WorldMacro == BattleMgr.battleType or
        BattleConstants.BattleType.CrossWorldMacro == BattleMgr.battleType
    then
        MessageInfo.ClearAllBlueImage()
        MainUI.ReSetBlueRootParent()
        WTokenMgr.CloseTokenMenu2()
    end

    if  BattleConstants.BattleType.CrossArena == BattleMgr.battleType or
        BattleConstants.BattleType.CrossArenaReplay == BattleMgr.battleType
    then
        CrossShot.Hide()
    end

    STeachMgr.CloseJump()

    BattleScheduler.End()

    BattleMgr.troopMgr:End()
    BattleMgr.troopMgr = nil

    BattleMgr.ui.End()
    BattleMgr.ui = nil

    BattleStage.End()

    FuncChainMgr.End()
    DelayCallMgr.End()

    BattleMgr.eventDispatcher:Dispose()
    BattleMgr.eventDispatcher = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI(BattleMgr.layout)
    BattleMgr.layout = nil

    BattleMgr.fixPushMessageNetSeqs = {}

    BattleEffectResLoader.End()
    BattleHelper.End()

    if BattleMgr.extraInfo.isRestarting then
        BattleMgr.extraInfo.isRestarting = nil
    
    else
        GuideMgr.CleanGuideInBattle()

        BattleTextNodePool.End()
        BattleMgr.wolfNodePool:Dispose()
        BattleMgr.wolfNodePool = nil
        
        BattleMgr.extraInfo = {}
    end

    BattleMgr.luaError = nil

    BattleMgr.battleType = nil

    BattleMgrCur = {}
end

function BattleMgr.OverUI()
    BattleMgr.isIn = false

    if BattleMgr.layout then
        wolf.UnitUIMgr:GetInstance():RemoveUI(BattleMgr.layout)
        BattleMgr.layout = nil
    end

    AppUser.RemoveUpdate("BattleMgr")

    if nil ~= BattleScheduler.battle and not BattleScheduler.battle:IsReplay() then
        local requset = "stopWatchBattle"
        if BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
            requset = "@cross" .. requset
        elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
            requset = "yz@" .. requset
        elseif BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
            requset = "arena@" .. requset
        elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
            requset = "coliseum@" .. requset
        elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
            requset = "ovo@" .. requset
        elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
            requset = "qmx@" .. requset
        end
        Network.Send_C(requset, {["battleId"] = BattleScheduler.battle.battleId})
    end

    if BattleConstants.BattleType.WorldMacro == BattleMgr.battleType then
        MessageInfo.ClearAllBlueImage()
        MainUI.ReSetBlueRootParent()
    end

    BattleMgr.luaError = nil

    BattleMgr.battleType = nil

    BattleMgrCur = {}
end

function BattleMgr.Update(delta)
    if nil ~= BattleMgr.extraInfo.toQuitParams then
        local quitParams = BattleMgr.extraInfo.toQuitParams
        BattleMgr.extraInfo.toQuitParams = nil
        BattleMgr.Quit_(Common.Unpack(quitParams))
        return
    end

    if BattleMgr.extraInfo.toRestart then
        BattleMgr.extraInfo.toRestart = nil
        BattleMgr.Restart_()
        return
    end

    if BattleMgr.paused then return end

    BattleMgr.frame = BattleMgr.frame + 1

    if BattleMgr.extraInfo.gcFrame then
        BattleMgr.extraInfo.gcFrame = nil
        return
    end

    delta = delta * BattleMgr.ratio

    AppUser.DoSafeFunc(function()
        DelayCallMgr.Update(delta)
        if BattleMgr.extraInfo.gcFrame then return end

        if BattleScheduler.started then
            BattleScheduler.Update(delta)
            if BattleMgr.extraInfo.gcFrame then return end
        end

        BattleMgr.troopMgr:Update(delta)
        if BattleMgr.extraInfo.gcFrame then return end

        BattleStage.Update(delta)
        BattleUI.Update(delta)
    end)

    BattleMgr.extraInfo.gcFrame = nil

    local errormsg = AppUser.GetLuaError()
    if errormsg then
        if nil == BattleMgr.luaError then
            BattleMgr.luaError = errormsg
        end
    end
end

function BattleMgr.AppResume()
    if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end

    if nil ~= BattleScheduler.battle and
        not (BattleScheduler.battle:IsReplay() or BattleScheduler.finishingImmediately)
    then
        BattleScheduler.FixPushMessage()
    end

    if nil ~= BattleScheduler.macroQueueScheduler then
        BattleScheduler.macroQueueScheduler:FixPushMessage()
    end
end

function BattleMgr.BeforeEnterScene()
    BattleMgr.sceneReady = false
end

function BattleMgr.OnSceneEnterTransitionFinish()
    BattleMgr.sceneReady = true

    if true == BattleMgr.quiting then
        BattleMgr.Quit()
    end
end

function BattleMgr.Quit(backSceneRestartOthers, cityIdJumpParams)
    BattleMgr.extraInfo.toQuitParams = Common.Pack(backSceneRestartOthers, cityIdJumpParams)
end

function BattleMgr.Restart()
    BattleMgr.extraInfo.toRestart = true
end

function BattleMgr.Quit_(backSceneRestartOthers, cityIdJumpParams)
    local function JumpToWorld()
        if cityIdJumpParams.isCross then
            CrossMgr.JumpToCity(cityIdJumpParams.cityId)
        else
            WorldMgr.JumpToCity(cityIdJumpParams.cityId)
        end
    end

    if "BattleScene" == PageMgr.GetCurSceneName() then
        if BattleMgr.sceneReady then
            if nil ~= cityIdJumpParams then
                WGroupMgr.JumpToCity(cityIdJumpTo)
            
            else
                if BattleMgr.extraInfo.worldBattleFinished then
                    PageMgr.BackScene(false)
                else
                    PageMgr.BackScene(backSceneRestartOthers)
                end
            end
        
        else
            BattleMgr.quiting = true
        end
    
    else
        PageMgr.CloseMgr()
    
        if nil ~= cityIdJumpParams then
            JumpToWorld()
        end 
    end
end

function BattleMgr.Restart_()
    local function DoRestart(restartArgs)
        BattleMgr.extraInfo.isRestarting = true

        if "BattleScene" == PageMgr.GetCurSceneName() then
            AppUser.RemoveUpdate("BattleMgr")
            PageMgr.EnterScene("BattleScene", restartArgs, nil, true)
    
        else
            PageMgr.CloseStackMgr("BattleMgr")
            PageMgr.OpenMgr("BattleMgr", restartArgs)
        end
    end

    if nil ~= BattleScheduler.macroQueueScheduler then
        local cityId = BattleScheduler.macroQueueScheduler.cityId
        DoRestart(Common.Pack(cityId, nil, nil, BattleScheduler.battle.type, true))
    
    elseif nil ~= BattleScheduler.battle then
        local battleId = BattleScheduler.battle.battleId
        DoRestart(Common.Pack(battleId, nil, nil, BattleScheduler.battle.type, true))
    end
end

--------------------------------------------------------------

function BattleMgr.OnBackKey()
    if nil == BattleScheduler.battle then
        BattleMgr.Quit()
    elseif BattleScheduler.battle:CanSurrender() then
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("", Common.DialogBox_Str("battle_surrender_confirm"), nil, nil, BattleMgr.Surrender, nil, BattleConstants.FUNCTION_NIL))
    elseif BattleScheduler.battle:CanFinishImmediately() then
        if BattleScheduler.battle:IsReplay() then
            BattleScheduler.finishingImmediately = true
        else
            BattleMgr.FinishBattleImmediately()
        end
    elseif BattleScheduler.battle:CanQuit() then
        BattleMgr.Quit()
    else
        MessageInfo.ShowMsgError("battle_cannot_quit")
    end
end

--------------------------------------------------------------

function BattleMgr.Pause()
    BattleMgr.paused = true
end

function BattleMgr.Resume()
    BattleMgr.paused = false
end

--------------------------------------------------------------

function BattleMgr.OverrideBattleConfig_(config)
    for k, v in pairs(config) do
        BattleConfig[k] = v
    end
end

function BattleMgr.ResetBattleConfig_()
    BattleConfig = {}
    BattleMgr.OverrideBattleConfig_(BattleMgr.configBackup)
end

--------------------------------------------------------------

function BattleMgr.GetWolfNodePool()
    return BattleMgr.wolfNodePool
end

function BattleMgr.GetTroopMgr()
    return BattleMgr.troopMgr
end

function BattleMgr.SetBattleRatio(ratio)
    if BattleMgr.ratio ~= tatio then
        BattleMgr.ratio = ratio

        BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_RATIO_CHANGED, BattleMgr.ratio)
    end
end

function BattleMgr.GetBattleRatio()
    return BattleMgr.ratio
end

function BattleMgr.ChangeBattlePause( pause )
    if not pause then
        BattleMgr.GoOn(function ( ... )
            BattleScheduler.SetPauseStatue(pause)
            BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_PAUSE_CHANGED,pause)
        end)
    else
        BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_PAUSE_CHANGED,pause)
    end
end

function BattleMgr.GoOn( callback )
    local function Recv(evt_data)
        if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("simulator@goOn", {}, Recv)
end

--------------------------------------------------------------

function BattleMgr.WatchBattle(id)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMgr.PlayBattle(recv_data.data, id)

        else
            BattleMgr.Quit()
        end
    end

    if BattleConstants.BattleType.WorldMacro == BattleMgr.battleType then
        Network.Send_A("battle@watchWar", {["areaId"] = id}, Recv)
        BattleScheduler.SetTerrainBG(WCityMgr.citylist[id].data.terrain, true)

    elseif BattleConstants.BattleType.PreWarMacro == BattleMgr.battleType then
        Network.Send_A("campWorld@watchWar", {["areaId"] = id}, Recv)
        BattleScheduler.SetTerrainBG(1, true)
   
    elseif BattleConstants.BattleType.CrossWorldMacro == BattleMgr.battleType then
        Network.Send_A("cross@battle@watchWar", {["areaId"] = id}, Recv)
        BattleScheduler.SetTerrainBG(1, true)

    elseif BattleConstants.BattleType.CrossExpeditionWorldMacro == BattleMgr.battleType then
        Network.Send_A("yz@battle@watchWar", {["areaId"] = id}, Recv)
        BattleScheduler.SetTerrainBG(1, true)
        
    elseif BattleConstants.BattleType.CrossConfrontationWorldMacro == BattleMgr.battleType then
        Network.Send_A("ovo@battle@watchWar", {["areaId"] = id}, Recv)
        BattleScheduler.SetTerrainBG(1, true)

    elseif BattleConstants.BattleType.AllStarGameWorldMacro == BattleMgr.battleType then
        Network.Send_A("qmx@battle@watchWar", {["areaId"] = id}, Recv)
        BattleScheduler.SetTerrainBG(1, true)

    elseif BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
        Network.Send_A("cross@watchBattle", {["battleId"] = id}, Recv)

    elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
        Network.Send_A("yz@watchBattle", {["battleId"] = id}, Recv)

    elseif BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
        Network.Send_A("arena@watchBattle", {["battleId"] = id}, Recv)
        
    elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
        Network.Send_A("coliseum@watchBattle", {["battleId"] = id}, Recv)

    elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
        Network.Send_A("ovo@watchBattle", {["battleId"] = id}, Recv)

    elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
        Network.Send_A("qmx@watchBattle", {["battleId"] = id}, Recv)

    else
        Network.Send_A("watchBattle", {["battleId"] = id}, Recv)
        if BattleMgr.extraInfo.terrain then
            BattleScheduler.SetTerrainBG(BattleMgr.extraInfo.terrain, false)
        end
    end

    return true
end

function BattleMgr.PlayReplay(battleReplayRequestWithParams)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMgr.PlayBattle(recv_data.data, BattleMgr.battleType)

        else
            BattleMgr.Quit()
        end
    end

    Network.Send_A(battleReplayRequestWithParams[1], battleReplayRequestWithParams[2] or {}, Recv)
end

function BattleMgr.PlayerReplayFile(fileName)
    BattleMgr.battleType = BattleConstants.BattleType.ReplayFile

    if BattleScheduler.StartWithReplayFile(fileName) then
        BattleScheduler.SetTerrainBG(1, false)
        return true
    else
        return false
    end
end

--------------------------------------------------------------

function BattleMgr.PlayBattle(data, ...)
    local args = {...}

    if nil ~= data["battleSnap"] then
        BattleScheduler.HandleInitData(data["battleSnap"], BattleMgr.battleType)
    end

    if nil ~= data["snap"] then
        assert(BattleHelper.IsMacroBattleType(BattleMgr.battleType))
        local cityId = args[1]

        if BattleHelper.IsMacroBattleType(BattleMgr.battleType) then
            WCityMgr.SetCurAreaId(cityId)
            WHandMgr.EnterMacBtl(cityId)
            WTokenMgr.ShowTokenMenu2(cityId)
        end

        BattleScheduler.HandleMacroData(data["snap"], cityId)
    end

    if nil ~= data["juqingId"] and 0 ~= data["juqingId"] then 
        BattleScheduler.HandleStoryData(data["juqingId"])
    end

    if nil ~= data["isAuto"] then
        BattleScheduler.auto = data["isAuto"]
    end

    if nil ~= data["battleSpeed"] then
        BattleScheduler.SetBattleRatioMagnification(data["battleSpeed"])
    end

    if nil ~= data["battleSnap"] then
        BattleScheduler.Start()
    end
end

--------------------------------------------------------------

function BattleMgr.GetBattleQueue(side, pageNo)
    local function Recv(evt_data)
        if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleScheduler.HandleBattleQueueData(side, pageNo, recv_data.data)

            BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, side, pageNo)
        end
    end
  
    local battleId
    if BattleHelper.IsMacroBattleType(BattleMgr.battleType) then
        battleId = BattleScheduler.macroQueueScheduler.battleId
    else
        battleId = BattleScheduler.battle.battleId
    end

    local isAtt = true
    if BattleConstants.Side.DEF == side then
        isAtt = false
    end

    local requset = "getBattleQueue"
    if BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
        requset = "cross@" .. requset
    elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
        requset = "yz@" .. requset
    elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
        requset = "ovo@" .. requset
    elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
        requset = "qmx@" .. requset
    end 
    Network.Send_B(requset, {["battleId"] = battleId, ["isAtt"] = isAtt, ["pageNo"] = pageNo}, Recv)
end

--------------------------------------------------------------

function BattleMgr.RecvWaitCountData(data)
    if not BattleMgr.net or not BattleMgr.isIn then return end
    if nil == BattleScheduler.battle or BattleScheduler.battle.battleId ~= data["battleId"] then return end
    
    BattleScheduler.HandleWaitCountData(data)
end

function BattleMgr.RecvOccupyCDData(data)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.battle or BattleScheduler.battle.battleId ~= data["battleId"] then return end
    
    if "OCCUPY_CD" == data["actType"] then
        BattleScheduler.HandleOccupyCDData(data)
    elseif "OCCUPY_CD_RM" == data["actType"] then
        BattleScheduler.HandleOccupyCDRemoveData(data)
    end
end

function BattleMgr.RecvMaxRoundData(data)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.battle or BattleScheduler.battle.battleId ~= data["battleId"] then return end
    
    BattleScheduler.HandleMaxRoundData(data)
end

function BattleMgr.RecvRoundsData(data)
    if not BattleMgr.net or not BattleMgr.isIn then return end
    
    if nil == BattleScheduler.battle and nil ~= BattleScheduler.macroQueueScheduler and BattleScheduler.macroQueueScheduler.battleId == data["battleId"] then
        assert(BattleConstants.RoundType.BATTLE_NEXT == data["battleRoundList"][1].type)
        assert(BattleHelper.IsMacroBattleType(BattleMgr.battleType))
        BattleScheduler.HandleInitData(data["battleRoundList"][1]["battleInfo"], BattleMgr.battleType)
        BattleScheduler.pushIdxCur = 1
        table.remove(data["battleRoundList"], 1)
    
        BattleScheduler.Start()
    end
    
    if nil ~= BattleScheduler.battle and BattleScheduler.battle.battleId == data["battleId"] then
        BattleScheduler.HandleRoundsListData(data["battleRoundList"])
    end
end

function BattleMgr.RecvBattleEndData(data)
    if not BattleMgr.net or not BattleMgr.isIn then return end
    if nil == BattleScheduler.battle or BattleScheduler.battle.battleId ~= data["battleId"] then return end
    
    BattleScheduler.HandleEndData(data)
end

function BattleMgr.RecvBattleSimData(data)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.battle or BattleConstants.BattleType.Sim ~= BattleScheduler.battle.type then return end
    
    BattleSimMgr.RecvBattleSimData(data)
end

function BattleMgr.RecvBattleSimAdvData(data)
--    if not BattleMgr.isIn then return end
    
    BattleSimMgr.RecvBattleSimAdvData(data)
end

--------------------------------------------------------------

function BattleMgr.RecvMacroActionsData(data)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.macroQueueScheduler or BattleScheduler.macroQueueScheduler.battleId ~= data["battleId"] then return end
    
    BattleScheduler.macroQueueScheduler:HandleActionsData(data)
end

function BattleMgr.RecvMacroBattleSnapData(data)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.macroQueueScheduler or BattleScheduler.macroQueueScheduler.battleId ~= data["snap"]["battleId"] then return end
    
    BattleScheduler.macroQueueScheduler:HandleBattleStartData(data["snap"])
end

--------------------------------------------------------------

function BattleMgr.FinishBattleImmediately(callback)
    if true == BattleScheduler.finishingImmediately then return end
    
    local function Recv(evt_data)
        if false == BattleMgr.isIn then return end
    
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleScheduler.finishingImmediately = true
    
            if nil ~= callback then callback() end
    
        else
            BattleMgr.Quit()
        end
    end

    Network.Send_A("battle@finishBattle", {["battleId"] = BattleScheduler.battle.battleId}, Recv)
end

function BattleMgr.Surrender(callback)
    if nil == BattleScheduler.battle or true == BattleScheduler.finishingImmediately then return end

    if BattleScheduler.BattleEndReceived() then
        BattleScheduler.finishingImmediately = true

    else
        local function Recv(evt_data)
            if false == BattleMgr.isIn then return end
            
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then

                if BattleConstants.BattleType.SimNew == BattleMgr.battleType then
                    BattleMgr.GoOn(function ( ... )
                        BattleScheduler.finishingImmediately = true
                        if nil ~= callback then callback() end
                    end)
                    return
                end
                BattleScheduler.finishingImmediately = true
                if nil ~= callback then callback() end
                
            else
                if not BattleScheduler.BattleEndReceived() then
                    BattleMgr.Quit()
                end
            end
        end

        Network.Send_A("battle@toFail", {["battleId"] = BattleScheduler.battle.battleId}, Recv)
    end
end

function BattleMgr.CastUltimateSkill(loc, targets, callback)
    if true == BattleScheduler.finishingImmediately then return end
    
    local function Recv(evt_data)
        if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end
    
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
            if nil ~= troopEntity and false == troopEntity:GetData().dead then
                troopEntity:EnterUltimateSkillCasting()
            end
    
            if nil ~= callback then callback() end
        end
    end
    
    local miniLoc = BattleConfig.ConverLoc2MiniLoc(loc)
    if targets then
        for i = 1, #targets do
            targets[i] = BattleConfig.ConverLoc2MiniLoc(targets[i])
        end
    else
        targets = {}
    end

    local requset = "skill@cast"
    if BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
        requset = "cross@" .. requset
    elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
        requset = "yz@" .. requset
    elseif BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
        requset = "arena@" .. requset
    elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
        requset = "coliseum@" .. requset
    elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
        requset = "ovo@" .. requset
    elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
        requset = "qmx@" .. requset
    end
    Network.Send_A(requset, {["battleId"] = BattleScheduler.battle.battleId, ["castUnitId"] = miniLoc, ["targetIds"] = targets}, Recv)
end

function BattleMgr.ResumeServerBattle(callback)
    local function Recv(evt_data)
        if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end
    
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if nil ~= callback then callback() end
        end
    end
    
    local requset = "battle@cleanPauseTime"
    if BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
        requset = "arena@" .. requset
    elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
        requset = "coliseum@" .. requset
    end
    Network.Send_A(requset, {["battleId"] = BattleScheduler.battle.battleId}, Recv)
end

function BattleMgr.SwitchAutoBattle(callback)
    local function Recv(evt_data)
        if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end
    
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleScheduler.auto = recv_data.data["isAuto"]
    
            if nil ~= callback then callback() end
        end
    end
    
    local requset = "battle@switchAuto"
    if BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
        requset = "cross@" .. requset
    elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
        requset = "yz@" .. requset
    elseif BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
        requset = "arena@" .. requset
    elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
        requset = "coliseum@" .. requset
    elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
        requset = "ovo@" .. requset
    elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
        requset = "qmx@" .. requset
    end
    Network.Send_A(requset, {["battleType"] = BattleScheduler.battle:GetAutoBattleType()}, Recv)
end

function BattleMgr.SwitchBattleRatioMagnification(callback)
    if nil ~= BattleScheduler.battle and BattleConstants.BattleType.ReplayFile == BattleScheduler.battle.type then
        local ratioMagnification = BattleScheduler.ratioMagnification * 2
        if ratioMagnification > 16 then ratioMagnification = 1 end
        BattleScheduler.SetBattleRatioMagnification(ratioMagnification)
        if nil ~= callback then callback() end
    
    else
        local function Recv(evt_data)
            if false == BattleMgr.isIn or nil == BattleScheduler.battle then return end
    
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                BattleScheduler.SetBattleRatioMagnification(recv_data.data["battleSpeed"])
    
                if nil ~= callback then callback() end
            end
        end
    
        Network.Send_A("battle@battleSpeed", {}, Recv)
    end
end

function BattleMgr.SwitchPauseState(  )
    BattleScheduler.SwitchPauseState()
end

--------------------------------------------------------------

function BattleMgr.FixPushMessage(battleId, fixType, pushIdxCur, onRecv)
    local netSeq
    local function Recv(evt_data)
    
        if false == BattleMgr.isIn then return end
--        if false == BattleMgr.net then return end
    
        local idx = table.indexof(BattleMgr.fixPushMessageNetSeqs, netSeq)
        if false == idx then return end
    
        table.remove(BattleMgr.fixPushMessageNetSeqs, idx)
    
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if nil ~= onRecv then onRecv(recv_data.data) end
        end
    end
    
    local requset = "battle@battleMessageFix"
    if BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) then
        requset = "cross@" .. requset
    elseif BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType) then
        requset = "yz@" .. requset
    elseif BattleHelper.IsCrossArenaBattleType(BattleMgr.battleType) then
        requset = "arena@" .. requset
    elseif BattleHelper.IsColiseumBattleType(BattleMgr.battleType) then
        requset = "coli@" .. requset
    elseif BattleHelper.IsConfrontationBattleType(BattleMgr.battleType) then
        requset = "ovo@" .. requset
    elseif BattleHelper.IsAllStarGameBattleType(BattleMgr.battleType) then
        requset = "qmx@" .. requset
    end
    netSeq = Network.Send_A(requset, {["battleId"] = battleId, ["maxId"] = BattleScheduler.pushIdxCur or 0, ["messageState"] = fixType}, Recv)
    table.insert(BattleMgr.fixPushMessageNetSeqs, netSeq)
end

--------------------------------------------------------------

function BattleMgr.GetCityBattleAreaId()
    return BattleScheduler.macroQueueScheduler.cityId
end

function BattleMgr.CanDuel()
    if BattleScheduler.macroQueueScheduler then
        local side = BattleScheduler.macroQueueScheduler:GetForceSide(PlayerData.force)
        if BattleConstants.Side.NULL ~= side then
            return BattleScheduler.macroQueueScheduler.forceMap[side].num > 1
        end
    end

    return false
end

--------------------------------------------------------------

function BattleMgr.OnHeroStateChanged(heroStates)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.macroQueueScheduler then return end
    
    BattleScheduler.macroQueueScheduler:OnHeroStateChanged(heroStates)
end

function BattleMgr.OnArmyFriendTip(armyData, tipType)
    if not BattleMgr.isIn then return end
    if nil == BattleScheduler.macroQueueScheduler then return end
    
    BattleScheduler.macroQueueScheduler:OnTroopFriendTip(armyData, tipType)
end

--------------------------------------------------------------

function BattleMgr.CollectGarbage(useFrame)
    if CollectGarbageManu() and useFrame then
        BattleMgr.extraInfo.gcFrame = true
    end
end

--------------------------------------------------------------

function BattleMgr.SetPreloadData(data)
    BattleMgr.preloadHeros = {}
    BattleMgr.preloadSoldiers = {}

    local sides = {"attacker", "defender"}
    for _, side in pairs(sides) do
        for _, troopInfo in pairs(data["battleSnap"][side]) do
            if 0 ~= troopInfo["ifHero"] and false == table.indexof(BattleMgr.preloadHeros, troopInfo["pic"]) then
                table.insert(BattleMgr.preloadHeros, troopInfo["pic"])
            end
            
            if false == table.indexof(BattleMgr.preloadSoldiers, troopInfo["actionName"]) then
                table.insert(BattleMgr.preloadSoldiers, troopInfo["actionName"])
            end
        end
    end
end

function BattleMgr.PreLoadNum()
    return 9
end

function BattleMgr.PreLoad(first)
    if first then
        BattleMgr.preLoadStep = 0

    else
        if 0 == BattleMgr.preLoadStep then
            FuncChainMgr.Start()
            BattleHelper.Start()
            BattleEffectResLoader.Start()

            if nil == BattleMgr.wolfNodePool then
                BattleMgr.wolfNodePool = BattleCls.CBattleWolfNodePool.new()
            end

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1

        elseif 1 == BattleMgr.preLoadStep then
            if not BattleMgr.wolfNodePool:IsPoolInited(BattleConstants.NodeType.NODE) then
                BattleMgr.wolfNodePool:InitPool(BattleConstants.NodeType.NODE, 400)
            end

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1

        elseif 2 == BattleMgr.preLoadStep then
            if not BattleMgr.wolfNodePool:IsPoolInited(BattleConstants.NodeType.DRAGON_BONES) then
                BattleMgr.wolfNodePool:InitPool(BattleConstants.NodeType.DRAGON_BONES, 20)
            end

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1

        elseif 3 == BattleMgr.preLoadStep then
            if not BattleMgr.wolfNodePool:IsPoolInited(BattleConstants.NodeType.ACTION) then
                BattleMgr.wolfNodePool:InitPool(BattleConstants.NodeType.ACTION, 200)
            end

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1

        elseif 4 == BattleMgr.preLoadStep then
            wolf.ActionMgr:GetInstance():PreloadFile("Data/Art/Action/battle/hitted.action")
            wolf.ActionMgr:GetInstance():PreloadFile("Data/Art/Action/battle/buff.action")
            wolf.ActionMgr:GetInstance():PreloadFile("Data/Art/Action/battle/other.action")

            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/Frame/battle/hitted/hitted1.plist")
            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/Frame/battle/hitted/hitted3.plist")

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1
        
        elseif 5 == BattleMgr.preLoadStep then
            AudioMgr.preloadSound("arrowHit")
            AudioMgr.preloadSound("skill")
            AudioMgr.preloadSound("castUltSkill")
            AudioMgr.preloadSound("dieQiBing")
            AudioMgr.preloadSound("dieNanBing")
            AudioMgr.preloadSound("dieNvBing")
            AudioMgr.preloadSound("qiBingATK")
            AudioMgr.preloadSound("buBingATK")
            AudioMgr.preloadSound("wunvATK")
            AudioMgr.preloadSound("gongBingATK")
            AudioMgr.preloadSound("gongBingHIT")
            AudioMgr.preloadSound("catapultATK")
            AudioMgr.preloadSound("selectedAsTarget")

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1

        elseif 6 == BattleMgr.preLoadStep then
            local loadingFuncs = {}
            local funcChain = FuncChainMgr.GetFuncChain()
            for _, heroName in pairs(BattleMgr.preloadHeros) do
                table.insert(loadingFuncs, {function(callback)
                    BattleEffectResLoader.PreloadAction("Data/Art/Action/role/hero/" .. heroName .. ".action", nil, callback)
                end})
            end
            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 0.5
            funcChain:PushFuncsCallbackLast(unpack(loadingFuncs))
            funcChain:Run(function()
                BattleMgr.preLoadStep = math.round(BattleMgr.preLoadStep + 0.5)
            end)

        elseif 7 == BattleMgr.preLoadStep then
            local loadingFuncs = {}
            local funcChain = FuncChainMgr.GetFuncChain()
            for _, soldierName in pairs(BattleMgr.preloadSoldiers) do
                table.insert(loadingFuncs, {function(callback)
                    BattleEffectResLoader.PreloadAction("Data/Art/Action/role/soldier/" .. soldierName .. ".action", nil, callback)
                end})
            end
            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 0.5
            funcChain:PushFuncsCallbackLast(unpack(loadingFuncs))
            funcChain:Run(function()
                BattleMgr.preLoadStep = math.round(BattleMgr.preLoadStep + 0.5)
            end)
       
        elseif 8 == BattleMgr.preLoadStep then
            if not BattleTextNodePool.IsStarted() then
                BattleTextNodePool.Start()
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.HURT, 15)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.HURT_CRITICAL, 5)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.DODGE, 3)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.EVADE, 3)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.GEM_DAMAGE, 3)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.MISS, 3)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.BUFF_STATUS, 6)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.BUFF_ATTR, 6)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.SKILL_NAME, 3)
                BattleTextNodePool.PreCreateTextNode(BattleConstants.TextNodeType.SKILL_NAME_WITH_PIC, 1)
            end

            BattleMgr.preLoadStep = BattleMgr.preLoadStep + 1
        end
    end

    return BattleMgr.preLoadStep
end

function BattleMgr.PreLoadFree()
    --
end

---sim
function BattleMgr.RequestTroopInfo( src_id )
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.TROOP_INFO_RECVED,recv_data.data.battleData)
        end
    end
    Network.Send_A("simulator@getCurrentBattleData", {position = src_id}, Recv)
end
