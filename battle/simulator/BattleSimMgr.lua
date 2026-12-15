BattleSimMgr = tableEx("BattleSimMgr", BattleSimMgr)

BattleSimMgr.modes = {}
BattleSimMgr.modes.NONE = 0
BattleSimMgr.modes.WHEEL = 1
BattleSimMgr.modes.SOLO = 2

function BattleSimMgr.Start()
    BattleSimMgr.data = {}
    BattleSimMgr.InitData_(nil, BattleSimMgr.modes.NONE)

    BattleSimMgr.view = (require "src.app.battle.simulator.BattleSimView").new()
end

function BattleSimMgr.Over()
    BattleSimMgr.view:Dispose()
    BattleSimMgr.view = nil

    BattleSimMgr.data = nil
end

function BattleSimMgr.InitData_(battleId, mode)
    BattleSimMgr.data.battleId = battleId
    BattleSimMgr.data.mode = mode
    BattleSimMgr.data.sidesInfo = {}
    for _, side in pairs(BattleConstants.Side) do
        BattleSimMgr.data.sidesInfo[side] = {}
        BattleSimMgr.data.sidesInfo[side].waitNum = 0
        BattleSimMgr.data.sidesInfo[side].winNum = 0
        BattleSimMgr.data.sidesInfo[side].queue = {}
        BattleSimMgr.data.sidesInfo[side].queue.pageTotal = 0
        BattleSimMgr.data.sidesInfo[side].queue.armies = {}
    end
    BattleSimMgr.data.replayFile = ""
end

function BattleSimMgr.StartWheel()
    BattleSimMgr.data = {}

    if BattleSimMgr.view:IsTick() then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                BattleSimMgr.InitData_(recv_data.data["battleId"], BattleSimMgr.modes.WHEEL)

                BattleSimMgr.data.sidesInfo[BattleConstants.Side.ATT].waitNum = recv_data.data["defWaitNum"]
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.DEF].waitNum = recv_data.data["attWaitNum"]

                BattleSimMgr.view:UpdateWaitNum(BattleConstants.Side.ATT)
                BattleSimMgr.view:UpdateWaitNum(BattleConstants.Side.DEF)
            end
        end
    
        Network.Send_A("test@tickBattle", {["times"] = 1}, Recv)
    
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                BattleSimMgr.InitData_(nil, BattleSimMgr.modes.WHEEL)

                BattleSimMgr.data.sidesInfo[BattleConstants.Side.ATT].waitNum = recv_data.data["attNum"]
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.DEF].waitNum = recv_data.data["defNum"]

                BattleSimMgr.view:UpdateWaitNum(BattleConstants.Side.ATT)
                BattleSimMgr.view:UpdateWaitNum(BattleConstants.Side.DEF)
            end
        end

        Network.Send_A("test@battle", {["times"] = 1}, Recv)
    end
end

function BattleSimMgr.StartSolo(times)
    BattleSimMgr.data = {}

    if BattleSimMgr.view:IsTick() then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                BattleSimMgr.InitData_(recv_data.data["battleId"], BattleSimMgr.modes.SOLO)

                BattleSimMgr.data.sidesInfo[BattleConstants.Side.ATT].winNum = 0
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.DEF].winNum = 0

                BattleSimMgr.view:UpdateWinNum(BattleConstants.Side.ATT)
                BattleSimMgr.view:UpdateWinNum(BattleConstants.Side.DEF)
            end
        end
    
        Network.Send_A("test@tickBattle", {["times"] = times}, Recv)
    
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                BattleSimMgr.InitData_(nil, BattleSimMgr.modes.SOLO)

                BattleSimMgr.data.sidesInfo[BattleConstants.Side.ATT].winNum = recv_data.data["attWinTimes"]
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.DEF].winNum = recv_data.data["defWinTimes"]

                BattleSimMgr.view:UpdateWinNum(BattleConstants.Side.ATT)
                BattleSimMgr.view:UpdateWinNum(BattleConstants.Side.DEF)
            end
        end

        Network.Send_A("test@battle", {["times"] = times}, Recv)
    end
end

function BattleSimMgr.WatchBattle()
    if nil ~= BattleSimMgr.data.battleId then
        BattleSimMgr.Hide()
        BattleMgr.WatchBattle(BattleSimMgr.data.battleId, BattleConstants.BattleType.Sim)
    elseif "" ~= BattleSimMgr.data.replayFile then
        if BattleMgr.PlayerReplayFile(BattleSimMgr.data.replayFile) then
            BattleSimMgr.Hide()
        end
    end
end

function BattleSimMgr.Show()
    BattleSimMgr.view:Show()
end

function BattleSimMgr.Hide()
    BattleSimMgr.view:Hide()
end

function BattleSimMgr.RecvBattleSimData(data)
    if nil ~= BattleSimMgr.data and data["battleId"] == BattleSimMgr.data.battleId then
        if BattleSimMgr.modes.WHEEL == BattleSimMgr.data.mode then
            if nil ~= data["attNum"] then
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.ATT].waitNum = data["attNum"]
                BattleSimMgr.view:UpdateWaitNum(BattleConstants.Side.ATT)
            end
            if nil ~= data["defNum"] then
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.DEF].waitNum = data["defNum"]
                BattleSimMgr.view:UpdateWaitNum(BattleConstants.Side.DEF)
            end

        elseif  BattleSimMgr.modes.SOLO == BattleSimMgr.data.mode then
            if nil ~= data["attWinTimes"] then
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.ATT].winNum = data["attWinTimes"]
                BattleSimMgr.view:UpdateWinNum(BattleConstants.Side.ATT)
            end
            if nil ~= data["defWinTimes"] then
                BattleSimMgr.data.sidesInfo[BattleConstants.Side.DEF].winNum = data["defWinTimes"]
                BattleSimMgr.view:UpdateWinNum(BattleConstants.Side.DEF)
            end
        end
    end

    if nil ~= BattleScheduler.battle then
        local sides = {}

        if BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].waitNum ~= data["attNum"] then
            BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].waitNum = data["attNum"]
            table.insert(sides, BattleConstants.Side.ATT)
        end
        if BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].waitNum ~= data["defNum"] then
            BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].waitNum = data["defNum"]
            table.insert(sides, BattleConstants.Side.DEF)
        end

        BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, sides)
    end
end

function BattleSimMgr.RunAdv(aptitude, breakLv, awake, attTreatureId, defTreatureId, treatureLv, n, m)
    Network.Send_A(
        "test@smallMoniBattle",
        {
            ["needAptitude"] = aptitude or 5,
            ["tupoLv"] = breakLv or 10,
            ["isJuexing"] = awake or 1,
            ["treasureId1"] = attTreatureId or 2023,
            ["treasureId2"] = defTreatureId or 2024,
            ["jlLv"] = treatureLv or 10,
            ["failCount"] = n or 3,
            ["groupCount"] = m or 10,
        })
end

function BattleSimMgr.RecvBattleSimAdvData(data)
    print("sim - " .. data.message)
end