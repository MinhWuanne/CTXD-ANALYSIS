BattleScheduler = BattleScheduler or {}

local _REPLAY_SPLIT = "$$"

function BattleScheduler.Init()
    BattleScheduler.battle = nil
    BattleScheduler.rounds = {}
    BattleScheduler.storyId = ""

    BattleScheduler.auto = false

    BattleScheduler.ratioLvTable = {1, 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 2.0, 2.5}
    BattleScheduler.ratioLvCur = 1
    BattleScheduler.ratioMagnification = 1

    BattleScheduler.pushIdxCur = 0

    BattleScheduler.started = false

    BattleScheduler.replayFileNameLatest = nil
end

function BattleScheduler.Free()
    BattleScheduler.battle = nil
    BattleScheduler.rounds = nil
    BattleScheduler.storyId = nil

    BattleScheduler.auto = nil

    BattleScheduler.ratioLvTable = nil
    BattleScheduler.ratioLvCur = nil
    BattleScheduler.ratioMagnification = nil

    BattleScheduler.pushIdxCur = nil

    BattleScheduler.started = nil

    BattleScheduler.replayFileNameLatest = nil
end

function BattleScheduler.Start()
    BattleHelper.Trace("Scheduler: Start")
    BattleScheduler.roundIdxCur = 0

    BattleScheduler.actWithChildrenFinishedListeners = {}

    BattleScheduler.finishingImmediately = false

    BattleScheduler.isPause = false
    BattleScheduler.storyShowing = false
    BattleScheduler.heroShowing = false
    BattleScheduler.guiding = false
    BattleScheduler.occupying = false

    BattleScheduler.terrain = nil

    BattleScheduler.heroShowQueue = {}
    BattleScheduler.heroDialogQueue = {}

    BattleScheduler.players = {}

    BattleScheduler.flags = {}

    BattleScheduler.soloPoses = nil

    BattleScheduler.ratioLvCur = 1
    BattleScheduler.UpdateBattleRatio_()

    if BattleConstants.BattleType.Story == BattleScheduler.battle.type then
        STeachMgr.ShowJump(STeachMgr.JUMP3, 3, function()
            ShowMgr.GoSelectCountry()
        end)
    end

    if not BattleHelper.IsMacroBattleType(BattleScheduler.battle.type) then
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleBg)
    end

    BattleScheduler.pushFixingCalling = false

    BattleScheduler.started = true

    local function TryStartNextRound()
        if BattleScheduler.roundIdxCur + 1 <= #BattleScheduler.rounds then
            BattleScheduler.waiting = false
            BattleScheduler.StartNextRound_()
        else
            BattleScheduler.waiting = true
            BattleScheduler.waitingTime = 0
        end
    end

    if BattleScheduler.macroQueueScheduler then
        BattleScheduler.macroQueueScheduler:CheckTroopEntitiesReadyAndRunFunc_(TryStartNextRound)
    else
        TryStartNextRound()
    end
end

function BattleScheduler.End()
    BattleScheduler.actWithChildrenFinishedListeners = {}

    BattleScheduler.battle = nil

    BattleScheduler.rounds = {}
    BattleScheduler.roundIdxCur = 0

    BattleScheduler.storyId = ""
    BattleScheduler.auto = false
    BattleScheduler.ratioMagnification = 1

    BattleScheduler.players = nil

    BattleScheduler.soloPoses = nil

    BattleScheduler.queues = nil

    BattleScheduler.finishingImmediately = nil

    BattleScheduler.storyShowing = nil
    BattleScheduler.heroShowing = nil
    BattleScheduler.guiding = nil
    BattleScheduler.occupying = nil

    BattleScheduler.terrain = nil

    BattleScheduler.flags = nil

    BattleScheduler.heroShowQueue = nil
    BattleScheduler.heroDialogQueue = nil

    if nil ~= BattleScheduler.macroQueueScheduler then
        BattleScheduler.macroQueueScheduler:End()
        BattleScheduler.macroQueueScheduler = nil
    end

    BattleScheduler.pushFixingCalling = nil
    BattleScheduler.waiting = nil
    BattleScheduler.waitingTime = nil

    if BattleScheduler.replayFile then
        BattleScheduler.replayFile:close()
        BattleScheduler.replayFile = nil
    end

    BattleScheduler.started = false

    BattleHelper.Trace("Scheduler: End")
end

function BattleScheduler.HandleInitData(data, battleType)
    print("BattleScheduler.HandleInitData")
    BattleScheduler.battle = BattleCls.CBattle.new()
    BattleScheduler.battle:Init(data, battleType)
    -- print(type(data["areaId"]))
    local temp = data["battleId"]:split("-")
    local areaId = temp[2]
    print(areaId)
    BattleScheduler.isBoss = false
    local boss_area = MainUI.GetBossArear()
    if boss_area and boss_area ~= -1 and tonumber(boss_area) == tonumber(areaId) then
        BattleScheduler.isBoss = true
    end
    
    BattleScheduler.queues = {}
    for _, side in pairs({BattleConstants.Side.ATT, BattleConstants.Side.DEF}) do
        BattleScheduler.queues[side] = {}
        BattleScheduler.queues[side].pageTotal = 0
        BattleScheduler.queues[side].armies = {}
        BattleScheduler.queues[side].num = 0
    end
    BattleScheduler.queues[BattleConstants.Side.ATT].num = data["attWaitNum"]
    BattleScheduler.queues[BattleConstants.Side.DEF].num = data["defWaitNum"]

    if data["id"] then
        BattleScheduler.pushIdxCur = data["id"] - 1
    else
        BattleScheduler.pushIdxCur = 0
    end   

    BattleScheduler.rounds = {}

    local runTroopsEnter = (0 == BattleScheduler.pushIdxCur and not BattleMgr.extraInfo.isRestartedBattle)

    local startData
    if not BattleScheduler.battle:HasSection() then
        if  #BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops > 0 or
            #BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops > 0
        then
            startData = {type = BattleConstants.RoundType.BATTLE_START}
        end
    else
        startData = {type = BattleConstants.RoundType.SECTION_START}
    end

    if nil ~= startData then 
        startData.runTroopsEnter = runTroopsEnter

        if startData.runTroopsEnter then
            BattleStage.FocusCamera(cc.p(0, 0), 0, 1 / 1.12, 0)
        end

        BattleScheduler.HandleOneRoundData(startData)
    end

    if BattleConstants.BattleType.ReplayFile ~= BattleScheduler.battle.type and data["occupyCd"] and data["occupyCd"] > 0 then
        local occupyCDData = {
            type = BattleConstants.RoundType.OCCUPY_CD,
            ["occupyCd"] = data["occupyCdMax"],
            ["occupyCdLeft"] = data["occupyCd"]}
        BattleScheduler.HandleOneRoundData(occupyCDData)
    end 

    if not BattleScheduler.battle:IsMacro() then
        BattleScheduler.SetTerrainBG(BattleScheduler.battle.terrain, false)
    end

    if BattleConstants.BattleType.ReplayFile ~= battleType and ConstantConfig.enableLog and ConstantConfig.isDebug then
        BattleScheduler.replayFileNameLatest = "BattleReplay__" .. os.date("_%m-%d-%H-%M-%S", os.time()) .. "__ID-" .. BattleScheduler.battle.battleId
        BattleScheduler.replayFile = io.open(wolf.Utility:GetUserSaveDirectory() .. BattleScheduler.replayFileNameLatest, "w")

        if BattleScheduler.replayFile then
            BattleScheduler.replayFile:write(Serializer.Serialize(data))
            BattleScheduler.replayFile:write("\n" .. _REPLAY_SPLIT .. "\n")
            BattleScheduler.replayFile:flush()
        end
    end
end

function BattleScheduler.StartWithReplayFile(fileName)
    local filePath = wolf.Utility:GetUserSaveDirectory() .. fileName
    local replayFile = io.open(filePath, "r")

    if nil == replayFile then return false end

    local function GetNextDataObj()
        local data = replayFile:read()
        if nil == data then return nil end

        local line = replayFile:read()
        while line and line ~= _REPLAY_SPLIT do
            data = data .. "\n" .. line
            line = replayFile:read()
        end

        data = Serializer.Unserialize(data)

        print("BATTLE_DATA")
        print(data)

        return data
    end

    BattleScheduler.HandleInitData(GetNextDataObj(), BattleConstants.BattleType.ReplayFile)
    BattleScheduler.Start()

    local roundData = GetNextDataObj()
    while roundData do
        BattleScheduler.HandleOneRoundData(roundData)
        roundData = GetNextDataObj()
    end

    replayFile:close()

    return true
end

function BattleScheduler.SetTerrainBG(terrain, isWorldMacro)
    if terrain ~= BattleScheduler.terrain then
        BattleScheduler.terrain = terrain

        local bg = display.newModule()

        if isWorldMacro then
            bg:SetFileInfo("Data/Art/UI_new/bg/city_battle_terrains.module")
            bg:SetModule(tostring(BattleScheduler.terrain))
            bg:SetAnchorPoint(cc.p(0.5, 0.5))

            BattleStage.SetBG(bg, 1 * wolf.SystemData:GetDefaultScreenW() / bg:GetRect().w, true)

        else
            bg:SetFileInfo("Data/Art/UI_new/bg/battle_terrains.module")
            bg:SetModule(tostring(BattleScheduler.terrain))
            bg:SetAnchorPoint(cc.p(0.5, 0.5))

            BattleStage.SetBG(bg, 1.165 * wolf.SystemData:GetDefaultScreenW() / bg:GetRect().w, true)
        end
    end
end

function BattleScheduler.SetBattleRatioMagnification(ratioMagnification)
    if ratioMagnification ~= BattleScheduler.ratioMagnification then
        BattleScheduler.ratioMagnification = ratioMagnification
        BattleScheduler.UpdateBattleRatio_()
    end
end

function BattleScheduler.UpdateBattleRatio_()
    BattleMgrCur.SetBattleRatio(
        BattleScheduler.ratioMagnification * BattleConfig.DEFAULT_RATIO * BattleScheduler.ratioLvTable[BattleScheduler.ratioLvCur])
end

function BattleScheduler.SwitchPauseState( )
    BattleMgrCur.ChangeBattlePause( not BattleScheduler.isPause)
    if not BattleScheduler.isPause ~= false then
        BattleScheduler.isPause = not BattleScheduler.isPause
    end
end

function BattleScheduler.SetPauseStatue( isPause )
    BattleScheduler.isPause = isPause
end

function BattleScheduler.HandleMacroData(data, cityId)
    BattleScheduler.macroQueueScheduler = BattleCls.CMacroQueueScheduler.new()
    BattleScheduler.macroQueueScheduler:HandleMacroData(data, cityId)

    BattleScheduler.macroQueueScheduler:Start()

--    BattleScheduler.SetTerrainBG(WCityMgr.citylist[cityId].data.terrain, true)
end

function BattleScheduler.FixPushMessage()
    if BattleScheduler.pushFixingCalling then return end

    BattleScheduler.pushFixingCalling = true
    BattleUI.ShowWaiting()

    if BattleConstants.BattleType.SimNew == BattleScheduler.battle.type then
        BattleScheduler.HandleRequsetNextRoundData()
    end

    BattleMgr.FixPushMessage(BattleScheduler.battle.battleId, 1, BattleScheduler.pushIdxCur, function(data)
        BattleScheduler.pushFixingCalling = false
--        BattleUI.HideWaiting()
        BattleScheduler.FixBattle(data["battleState"],data)
        -- if nil == data["battleState"] then
    
        -- elseif "PROCESS" == data["battleState"] then
        --     if 0 == data["messageFixedNum"] then
        --     else 
        --     end
        
        -- elseif "MAX" == data["battleState"] then
        --     BattleMgr.Restart()
        
        -- elseif "END" == data["battleState"] then
        --     BattleUI.HideWaiting()

        --     if nil ~= data["battleEndMessage"] then
        --         BattleScheduler.waiting = false
        --         BattleScheduler.finishingImmediately = true
        --         BattleScheduler.HandleEndData(data["battleEndMessage"][1])
        --     else
        --         BattleMgr.Quit()
        --     end
        -- end
    end)
end

function BattleScheduler.FixBattle( msg,_battledata )
    if nil == msg then
    
        elseif "PROCESS" == msg then
            if 0 == _battledata["messageFixedNum"] then
            else 
            end
        
        elseif "MAX" == msg then
            BattleMgr.Restart()
        
        elseif "END" == msg then
            BattleUI.HideWaiting()

            if nil ~= _battledata["battleEndMessage"] then
                BattleScheduler.waiting = false
                BattleScheduler.finishingImmediately = true
                BattleScheduler.HandleEndData(_battledata["battleEndMessage"][1])
            else
                BattleMgr.Quit()
            end
        end
end


function BattleScheduler.CheckPushMessageIdxAndHandleData_(data, handleFunc)
    if BattleConstants.BattleType.Sim == BattleScheduler.battle.type then
        BattleUI.HideWaiting()
        
        handleFunc(data)
        
        return
    end

    -----------------------------------------------------------

    assert(nil ~= data["id"])
    
    if BattleScheduler.pushIdxCur + 1 == data["id"] then
        BattleUI.HideWaiting()

        BattleScheduler.pushIdxCur = data["id"]
        BattleHelper.Trace("Push Index ++ " .. data["id"])

        handleFunc(data)
    
    else
        BattleHelper.Trace("Push Drop: " .. BattleScheduler.pushIdxCur .. "_" .. data["id"])
    end
end

function BattleScheduler.HandleEndData(data)
    if  BattleConstants.BattleType.World == BattleScheduler.battle.type or
        BattleConstants.BattleType.PreWar == BattleScheduler.battle.type or
        BattleConstants.BattleType.CrossWorld == BattleScheduler.battle.type
    then
        BattleMgr.extraInfo.worldBattleFinished = true
    end

    BattleScheduler.CheckPushMessageIdxAndHandleData_(data, BattleScheduler.HandleOneRoundData)
end

function BattleScheduler.HandleRoundsListData(data)
    for _, roundData in pairs(data) do
        BattleScheduler.CheckPushMessageIdxAndHandleData_(roundData, BattleScheduler.HandleOneRoundData)
    end
end

function BattleScheduler.HandleOccupyCDData(data)
    BattleScheduler.CheckPushMessageIdxAndHandleData_(data, BattleScheduler.HandleOneRoundData)
end

function BattleScheduler.HandleOccupyCDRemoveData(data)
    BattleScheduler.CheckPushMessageIdxAndHandleData_(data, function(data)
        local round = nil
        for i = #BattleScheduler.rounds, 1, -1 do
            round = BattleScheduler.rounds[i]
            if round.started then
                break
            end
    
            if BattleConstants.RoundType.OCCUPY_CD == round.type then
                table.remove(BattleScheduler.rounds, i)
            end
        end
    
        round = BattleScheduler.rounds[BattleScheduler.roundIdxCur]
        if nil ~= round and BattleConstants.RoundType.OCCUPY_CD == round.type then
            round:RemoveCD()
        end
    end)
end

function BattleScheduler.HandleRequsetNextRoundData(  )
    if not BattleScheduler.isPause then
        BattleMgr.GoOn()
    end
end

function BattleScheduler.HandleMaxRoundData(data)
    BattleScheduler.CheckPushMessageIdxAndHandleData_(data, BattleScheduler.HandleOneRoundData)
end

function BattleScheduler.HandleOneRoundData(data)
    if BattleScheduler.finishingImmediately and BattleConstants.RoundType.BATTLE_END ~= data["type"] then
        return
    end

    local round = RoundFactory.CreateRound(data, #BattleScheduler.rounds + 1)

    if not (BattleConstants.BattleType.ReplayFile == BattleScheduler.battle.type and BattleConstants.RoundType.OCCUPY_CD == round.type) then
        table.insert(BattleScheduler.rounds, round)
    end

    if nil ~= BattleScheduler.replayFile then
        BattleScheduler.replayFile:write(Serializer.Serialize(data))
        BattleScheduler.replayFile:write("\n" .. _REPLAY_SPLIT .. "\n")
        BattleScheduler.replayFile:flush()
    end
end

function BattleScheduler.HandleStoryData(data)
    BattleScheduler.storyId = data
end

function BattleScheduler.HandleWaitCountData(data)
    local sides = {}
    if BattleScheduler.queues[BattleConstants.Side.ATT].num ~= data["attCount"] then
        BattleScheduler.queues[BattleConstants.Side.ATT].num = data["attCount"]
        BattleScheduler.queues[BattleConstants.Side.ATT].armies = {}
        table.insert(sides, BattleConstants.Side.ATT)
    end
    if BattleScheduler.queues[BattleConstants.Side.DEF].num ~= data["defCount"] then
        BattleScheduler.queues[BattleConstants.Side.DEF].num = data["defCount"]
        BattleScheduler.queues[BattleConstants.Side.DEF].armies = {}
        table.insert(sides, BattleConstants.Side.DEF)
    end
    BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, sides)
    if BattleScheduler.macroQueueScheduler then
        BattleScheduler.macroQueueScheduler:HandleForceMapData(data)
    end
end

function BattleScheduler.HandleBattleQueueData(side, pageNo, data)
    local armyInQueue = nil
    if BattleScheduler.battle:ControlBattleQueue() then
        BattleScheduler.queues[side].armies = {}
        for _, armyInfo in pairs(data["unitList"]) do
            armyInQueue = BattleCls.CArmyInQueue.new()
            armyInQueue:Init(armyInfo)
            if BattleScheduler.battle:IsPvE() and BattleConstants.Side.ATT == side then
                armyInQueue.playerName = PlayerData.name
                armyInQueue.playerPic = PlayerData.playerPic
                armyInQueue.playerLv = PlayerData.player_lv
            else
                armyInQueue.playerName = ""
                armyInQueue.playerPic = armyInQueue.chiefHeroPic
                armyInQueue.playerLv = 1
            end
            table.insert(BattleScheduler.queues[side].armies, armyInQueue)
        end
    
    else
        BattleScheduler.queues[side].pageTotal = data["allPage"]

        local idx = data["allPage"] * BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE + 1
        local len = #BattleScheduler.queues[side].armies
        for i = idx, len do
             BattleScheduler.queues[side].armies[i] = nil
        end

        idx = (data["pageNo"] - 1) * BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE + 1
        for i = idx, idx + BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE do
            BattleScheduler.queues[side].armies[i] = nil
        end

        idx = (data["pageNo"] - 1) * BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE + 1
        for _, armyInfo in pairs(data["unitList"]) do
            armyInQueue = BattleCls.CArmyInQueue.new()
            armyInQueue:Init(armyInfo)
            BattleScheduler.queues[side].armies[idx] = armyInQueue
            idx = idx + 1
        end
    end
end

function BattleScheduler.Update(delta)
    for _, player in pairs(BattleScheduler.players) do
        player:Update(delta)
    end

    if nil ~= BattleScheduler.battle then
        if BattleScheduler.waiting then
            if BattleScheduler.roundIdxCur + 1 <= #BattleScheduler.rounds then
                if not BattleScheduler.battle:ShouldPlaySkill() then
                    BattleMgr.CollectGarbage(true)
                end

                BattleScheduler.waiting = false
                BattleScheduler.StartNextRound_()
            
            elseif not BattleScheduler.pushFixingCalling then
                BattleScheduler.waitingTime = BattleScheduler.waitingTime + delta / BattleMgrCur.GetBattleRatio()
                if BattleScheduler.waitingTime > 2 then
                    if BattleScheduler.battle:IsReplay() or BattleScheduler.finishingImmediately then
                        MessageInfo.ShowMsgError("battle_network_error")
                        BattleMgr.Quit()
                    else
                        BattleScheduler.waitingTime = -3
                        -- BattleScheduler.FixPushMessage()
                    end

                elseif BattleScheduler.waitingTime > 5 or (BattleScheduler.dis_round and BattleScheduler.dis_round > 3 ) then
                    BattleScheduler.FixBattle("MAX")
                end
            end
        
        elseif BattleScheduler.roundIdxCur >= 1 and
            not BattleScheduler.storyShowing and
            not BattleScheduler.heroShowing and
            not BattleScheduler.guiding and
            not BattleScheduler.occupying
        then
            local round
            for _, player in pairs(BattleScheduler.players) do
                player.duration = player.duration + delta / BattleMgrCur.GetBattleRatio()
                round = BattleScheduler.rounds[player.act.roundIdx]

                if  (BattleConstants.RoundType.BATTLE_RUNNING == round.type and player.duration > 8) or
                    (BattleConstants.RoundType.BATTLE_RUNNING ~= round.type and player.duration > 15)
                then
                    local roundDetail = round:TraceUnFinished()
                    
                    Utils.RemoteErrorLog("BattleScheduler.Update() TIMEOUT DETAIL\n" .. roundDetail)
                    if BattleMgr.luaError then
                        Utils.RemoteLog("BattleScheduler.Update() TIMEOUT FIRSTERROR", BattleMgr.luaError)
                    end

                    if BattleScheduler.battle:IsReplay() or BattleScheduler.finishingImmediately then
                        BattleMgr.Quit()
                    else
                        BattleMgr.Restart()
                    end

                    break
                end
            end
        end
    end

    return false
end

function BattleScheduler.BattleEndReceived()
    return BattleConstants.RoundType.BATTLE_END == BattleScheduler.rounds[#BattleScheduler.rounds].type
end

function BattleScheduler.OnRoundFinished(roundIdx)
    assert(roundIdx == BattleScheduler.roundIdxCur)

    BattleUI.panelBattleInfo.lblRoundIdx:SetTextStr("")

    if not BattleScheduler.battle:IsReplay() and BattleConstants.BattleType.Sim ~= BattleScheduler.battle.type then
        BattleScheduler.dis_round = #BattleScheduler.rounds - BattleScheduler.roundIdxCur
        if #BattleScheduler.rounds - BattleScheduler.roundIdxCur > 1 and BattleScheduler.ratioLvCur < #BattleScheduler.ratioLvTable then
            BattleScheduler.ratioLvCur = BattleScheduler.ratioLvCur + 1
            BattleScheduler.UpdateBattleRatio_()
        elseif #BattleScheduler.rounds == BattleScheduler.roundIdxCur and BattleScheduler.ratioLvCur > 1 then
            BattleScheduler.ratioLvCur = BattleScheduler.ratioLvCur - 1
            BattleScheduler.UpdateBattleRatio_()
        end
    end

    local round = BattleScheduler.rounds[roundIdx]
    if BattleConstants.RoundType.BATTLE_END ~= round.type then
        BattleScheduler.waiting = true
        BattleScheduler.waitingTime = 0
    else
        BattleScheduler.battle = nil
    end
end

function BattleScheduler.StartNextRound_()
    BattleScheduler.roundIdxCur = BattleScheduler.roundIdxCur + 1

    BattleMgr.luaError = nil

    local round = BattleScheduler.rounds[BattleScheduler.roundIdxCur]
    if BattleScheduler.finishingImmediately and BattleConstants.RoundType.BATTLE_END ~= round.type then
        if BattleScheduler.roundIdxCur + 1 <= #BattleScheduler.rounds then
            BattleScheduler.waiting = false
            BattleScheduler.StartNextRound_()
        else
            BattleScheduler.dis_round = 0
            BattleScheduler.waiting = true
            BattleScheduler.waitingTime = 0
        end
        return
    end

    round:Start()
end

function BattleScheduler.GetRound(roundIdx)
    return BattleScheduler.rounds[roundIdx]
end

function BattleScheduler.PlayAct(act, ...)
    if act.started then return end

    local player = ActPlayerFactory.CreateActPlayer(act)
    
    assert(nil ~= player, act.type)

    act:AddEventListener(BattleConstants.EventType.ACT_STARTED, BattleScheduler.OnActStarted_)

    player:Init()
    player:Run(act, ...)

    return player
end

function BattleScheduler.OnActStarted_(act)
    act:RemoveEventListener(BattleConstants.EventType.ACT_STARTED, BattleScheduler.OnActStarted_)

    table.insert(BattleScheduler.players, act.player)

    act:AddEventListener(BattleConstants.EventType.ACT_FINISHED, BattleScheduler.OnActFinished_)
end

function BattleScheduler.OnActFinished_(act)
    act:RemoveEventListener(BattleConstants.EventType.ACT_FINISHED, BattleScheduler.OnActFinished_)

    table.removebyvalue(BattleScheduler.players, act.player)
end

function BattleScheduler.OnActWithChildrenFinished(act)
    if nil ~= BattleScheduler.actWithChildrenFinishedListeners[act] then
        for _, listener in pairs(BattleScheduler.actWithChildrenFinishedListeners[act]) do
            listener(act)
        end
        BattleScheduler.actWithChildrenFinishedListeners[act] = nil
    end
end

function BattleScheduler.GenerateTroopSoloPoses()
    BattleScheduler.soloPoses = {}

    for i, troop in pairs(BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops) do
        BattleScheduler.soloPoses[troop.loc] = BattleConfig.GetTroopSoloPos(i)
    end

    for j , troop in pairs(BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops) do
        BattleScheduler.soloPoses[troop.loc] = BattleConfig.GetTroopSoloPos(j + BattleConfig.DEF_OFFSET)
    end
end

function BattleScheduler.ShiftBattleQueueForReplay(side)
    local armyFighting

    BattleScheduler.queues[side].num = BattleScheduler.queues[side].num - 1
    table.remove(BattleScheduler.queues[side].armies, 1)
    armyFighting = BattleScheduler.queues[side].armies[1]

    if nil ~= armyFighting then
        armyFighting.state = WTag.UNIT_FIGHT
    end

    BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, {side})
    BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, side, 1)
end

function BattleScheduler.GetTroopSoloPos(loc)
    return BattleScheduler.soloPoses[loc]
end

function BattleScheduler.PushHeroShowQueue(entityTroop, showFinishCallback)
    table.insert(BattleScheduler.heroShowQueue, {entityTroop, showFinishCallback})

    if 1 == #BattleScheduler.heroShowQueue then
        BattleScheduler.PlayNextHeroShow_()
    end
end

function BattleScheduler.PlayNextHeroShow_()
    local entityTroop = BattleScheduler.heroShowQueue[1][1]
    local showFinishCallback = BattleScheduler.heroShowQueue[1][2]

    local function OnShowOver()
        table.remove(BattleScheduler.heroShowQueue, 1)
        BattleScheduler.heroShowing = false

        if nil ~= showFinishCallback then showFinishCallback() end

        if #BattleScheduler.heroShowQueue > 0 then
            BattleScheduler.PlayNextHeroShow_()
        end
    end

    BattleScheduler.heroShowing = true
    entityTroop:PlayHeroShow(OnShowOver)
end

function BattleScheduler.PushHeroDialogQueue(entityTroop, dialog, dialogFinishCallback)
    table.insert(BattleScheduler.heroDialogQueue, {entityTroop, dialog, dialogFinishCallback})

    if 1 == #BattleScheduler.heroDialogQueue then
        BattleScheduler.PlayNextHeroDialog_()
    end
end

function BattleScheduler.PlayNextHeroDialog_()
    local entityTroop = BattleScheduler.heroDialogQueue[1][1]
    local dialog = BattleScheduler.heroDialogQueue[1][2]
    local dialogFinishCallback = BattleScheduler.heroDialogQueue[1][3]

    local function OnDialogOver()
        table.remove(BattleScheduler.heroDialogQueue, 1)

        if nil ~= dialogFinishCallback then dialogFinishCallback() end

        if #BattleScheduler.heroDialogQueue > 0 then
            BattleScheduler.PlayNextHeroDialog_()
        end
    end

    entityTroop:HeroDialog(dialog, OnDialogOver)
end