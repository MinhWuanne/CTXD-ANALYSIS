local MacroQueueScheduler = class("MacroQueueScheduler")

function MacroQueueScheduler:Start()
    BattleUI.UpdateMacroInfo()

    if BattleConstants.BMCityState.PEACE == self.cityState then
        BattleUI.ShowMacroPieceTip()
    end

    BattleUI.UpdateMacroForceMap(BattleConstants.Side.ATT)
    BattleUI.UpdateMacroForceMap(BattleConstants.Side.DEF)

    if BattleConstants.BMCityState.FIGHT == self.cityState then
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleBg)
    end

    self.duelPerformers = {}

    self.troopFriendDelaycalls = {}
end

function MacroQueueScheduler:End()
    self.battleId = nil

    self.cityState = nil

    self.cityId = nil
    self.cityName = nil

    self.forceMap = nil

    self.queues = nil

    self.troopEntitiesReady = nil
    self.troopEntitiesReadyCallbacks = nil

    for _, duelPerformer in pairs(self.duelPerformers) do
        duelPerformer:Dispose()
    end

    for armyId, delayCall in pairs(self.troopFriendDelaycalls) do
        DelayCallMgr.CancelDelayCall(delayCall)
    end
    self.troopFriendDelaycalls = nil

    self.pushIdxCur = nil
end

function MacroQueueScheduler:HandleMacroData(data, cityId)
    self.battleId = data["battleId"]

    self.cityId = cityId
    if BattleConstants.BattleType.WorldMacro == BattleMgr.battleType then
        self.cityName = WCityMgr.citylist[self.cityId].data.name
    elseif BattleConstants.BattleType.CrossWorldMacro == BattleMgr.battleType then
        self.cityName = WCityMgr.citylist[self.cityId].data.name
    elseif BattleConstants.BattleType.CrossConfrontationWorldMacro == BattleMgr.battleType then
        self.cityName = WCityMgr.citylist[self.cityId].data.name
    elseif BattleConstants.BattleType.AllStarGameWorldMacro == BattleMgr.battleType then
        self.cityName = WCityMgr.citylist[self.cityId].data.name
    elseif BattleConstants.BattleType.PreWarMacro == BattleMgr.battleType then
        self.cityName = ""
    else
        self.cityName = ""
    end

    self.queues = {}
    self.queues[BattleConstants.Side.ATT] = {}
    self.queues[BattleConstants.Side.DEF] = {}

    self.forceMap = {}
    self.forceMap[BattleConstants.Side.ATT] = {}
    self.forceMap[BattleConstants.Side.ATT].num = data["attUnitCount"]
    self.forceMap[BattleConstants.Side.ATT].forces = {}
    for force, num in pairs(data["attForceMap"] or {}) do
        self.forceMap[BattleConstants.Side.ATT].forces[tonumber(force)] = num
    end
    self.forceMap[BattleConstants.Side.DEF] = {}
    self.forceMap[BattleConstants.Side.DEF].num = data["defUnitCount"]
    self.forceMap[BattleConstants.Side.DEF].forces = {}
    for force, num in pairs(data["defForceMap"] or {}) do
        self.forceMap[BattleConstants.Side.DEF].forces[tonumber(force)] = num
    end

    self.cityState = self:CalcCityStateByHeroStates_(WArmyMgr.GetArmyStates())

    self.pushIdxCur = data["id"] - 1

    -------------------------------------------------------------------
    
    self.troopEntitiesReady = false
    self.troopEntitiesReadyCallbacks = {}

    local i
    local troopEntity

    local funcChain = FuncChainMgr.GetFuncChain()
    
    i = 1
    for _, troopData in ipairs(data["attList"]) do
        local troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(troopData)
        troop.loc = BattleConfig.GetQueueLoc(i, troop.side)
        table.insert(self.queues[BattleConstants.Side.ATT], troop)

        funcChain:PushFunc(function(callback)
            troopEntity = BattleMgr.troopMgr.macroQueueTroopMgr:CreateTroopEntity(troop)
            DelayCallMgr.DelayCall(callback, DelayCallMgr.NEXT_FRAME)
        end)

        i = i + 1

    end
    
    i = 1
    for _, troopData in ipairs(data["defList"]) do
        local troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(troopData)
        troop.loc = BattleConfig.GetQueueLoc(i, troop.side)
        table.insert(self.queues[BattleConstants.Side.DEF], troop)

        funcChain:PushFunc(function(callback)
            troopEntity = BattleMgr.troopMgr.macroQueueTroopMgr:CreateTroopEntity(troop)
            if BattleConstants.BMCityState.PEACE == self.cityState then
                troopEntity:Hide()
            end
            DelayCallMgr.DelayCall(callback, DelayCallMgr.NEXT_FRAME)
        end)

        i = i + 1
    end

    funcChain:Run(function()
        self.troopEntitiesReady = true
        for _, func in pairs(self.troopEntitiesReadyCallbacks) do
            func()
        end
        self.troopEntitiesReadyCallbacks = nil
    end)
end

function MacroQueueScheduler:CheckTroopEntitiesReadyAndRunFunc_(func)
    if self.troopEntitiesReady then
        func()
    else
        table.insert(self.troopEntitiesReadyCallbacks, func)
    end
end

function MacroQueueScheduler:CalcCityStateByHeroStates_(heroStates)
    if self.forceMap[BattleConstants.Side.ATT].num > 0 then
        return BattleConstants.BMCityState.FIGHT
    
    else
        local cityState
        for id, hero in pairs(heroStates) do
            if hero.areaId == self.cityId then
                if WTag.UNIT_WAIT == hero.state then
                    cityState = BattleConstants.BMCityState.WAIT
                    break
                end
            end
        end

        if BattleConstants.BMCityState.WAIT ~= cityState then
            cityState = BattleConstants.BMCityState.PEACE
        end

        return cityState
    end
end

--------------------------------------------------------------

function MacroQueueScheduler:OnHeroStateChanged(heroStates)
    if BattleConstants.BMCityState.PEACE == self.cityState then
        self.cityState = self:CalcCityStateByHeroStates_(heroStates)

        if BattleConstants.BMCityState.WAIT == self.cityState then
            for _, troopEntity in pairs(BattleMgr.troopMgr.macroQueueTroopMgr:GetAllTroopEntities()) do
                if BattleConstants.Side.DEF == troopEntity:GetSide() then 
                    troopEntity:Show()
                    troopEntity:JoinBattle(BattleConstants.BMTroopInOutWay.MOVE)
                end
            end

            BattleUI.HideMacroPieceTip()
        end
    end
end

function MacroQueueScheduler:OnTroopFriendTip(armyData, tipType)
    if PlayerData.player_lv > UnLockMgr.FTIP_LEVEL then return end

    if nil ~= self.troopFriendDelaycalls[armyData.armyId] then
        DelayCallMgr.CancelDelayCall(self.troopFriendDelaycalls[armyData.armyId])
        self.troopFriendDelaycalls[armyData.armyId] = nil
    end

    local targetTroopEntity
    local function FindTroop()
        for _, troopEntity in pairs(BattleMgr.troopMgr.macroQueueTroopMgr:GetAllTroopEntities()) do
            if troopEntity:GetData().uniqueId == PlayerData.uniqueId and troopEntity:GetData().armyId == armyData.armyId then
                targetTroopEntity = troopEntity
                break
            end
        end
    end

    if WTag.WAIT_BATTLE == tipType or DUEL_BATTLE == tipType then
        self.troopFriendDelaycalls[armyData.armyId] = DelayCallMgr.DelayCall(function()
            self.troopFriendDelaycalls[armyData.armyId] = nil

            local tip = wolf.TranslateMgr:GetInstance():GetText("city_battle_troop_tip_" .. tipType)

            FindTroop()
            if targetTroopEntity then
                targetTroopEntity:HeroDialog(tip)
            end

            BattleUI.ShowMacroTroopInQueueTip(self:GetForceSide(armyData.force), armyData.mainGeneralName, tip)


            if WTag.WAIT_BATTLE == tipType then
                BattleUI.ShowMacroTroopInQueueFromWaitEffect(armyData.id)
            end
        end, 1)

    else
        self.troopFriendDelaycalls[armyData.armyId] = nil

        FindTroop()
        if targetTroopEntity then
            targetTroopEntity:HeroShutUp()
        end
    end
end

--------------------------------------------------------------

-- return whether fixing push messages is called or not
function MacroQueueScheduler:CheckPushMessageIdxAndHandleData_(data, handleFunc)
    if data["id"] < self.pushIdxCur + 1 then
        return false

    elseif data["id"] == self.pushIdxCur + 1 then
        self.pushIdxCur = data["id"]

        handleFunc(data)
        return false

    else
        self:FixPushMessage()
        return true
    end
end

function MacroQueueScheduler:FixPushMessage()
    BattleMgr.FixPushMessage(self.battleId, 0, self.pushIdxCur, function(data)
        if nil == data["battleState"] then
    
        elseif "PROCESS" == data["battleState"] then
            if 0 == data["messageFixedNum"] then
            else
            end
    
        elseif "MAX" == data["battleState"] then
            BattleMgr.Restart()
    
        elseif "END" == data["battleState"] then
            BattleMgr.Quit()
        end
    end)
end

--------------------------------------------------------------

function MacroQueueScheduler:HandleBattleStartData(data)
    self:CheckTroopEntitiesReadyAndRunFunc_(function()
        self:CheckPushMessageIdxAndHandleData_(data, function(data)
            if BattleConstants.BMCityState.PEACE == self.cityState then
                for _, troopEntity in pairs(BattleMgr.troopMgr.macroQueueTroopMgr:GetAllTroopEntities()) do
                    if BattleConstants.Side.DEF == troopEntity:GetSide() then 
                        troopEntity:Show()
                        troopEntity:JoinBattle(BattleConstants.BMTroopInOutWay.MOVE)
                    end
                end
            end

            self.cityState = BattleConstants.BMCityState.FIGHT

            BattleUI.HideMacroPieceTip()

            AudioMgr.PlayMusic(AudioMgr.MusicType.BattleBg)

            self.forceMap[BattleConstants.Side.ATT].num = data["attUnitCount"]
            self.forceMap[BattleConstants.Side.ATT].forces = {}
            for force, num in pairs(data["attForceMap"] or {}) do
                self.forceMap[BattleConstants.Side.ATT].forces[tonumber(force)] = num
            end

            BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_MACRO_FORCE_MAP_CHANGED, {BattleConstants.Side.ATT})

            assert(nil == next(self.queues[BattleConstants.Side.ATT]))

            local troop
            local troopEntity
            local posInQueue = 1
            for _, troopData in ipairs(data["attList"]) do
                troop = BattleCls.CTroop.new()
                troop:InitWithTroopData(troopData)
                troop.loc = BattleConfig.GetQueueLoc(posInQueue, troop.side)
                table.insert(self.queues[BattleConstants.Side.ATT], troop)

                BattleMgr.troopMgr.macroQueueTroopMgr:PerformTroopIn(troop)

                posInQueue = posInQueue + 1
            end
        end)
    end)
end

function MacroQueueScheduler:HandleActionsData(data)
    self:CheckTroopEntitiesReadyAndRunFunc_(function()
        self:CheckPushMessageIdxAndHandleData_(data, function(data)
            for _, actData in pairs(data["actions"]) do
                if "TROOP_FIGHT" == actData["type"] then
                    self:HandleTroopFightActData_(actData)
                elseif "TROOP_IN" == actData["type"] and BattleConstants.BMTroopInOutWay.FIGHT_FINISH ~= actData["way"] then
                    self:HandleTroopInActData_(actData)
                elseif "TROOP_OUT" == actData["type"] and BattleConstants.BMTroopInOutWay.DIE ~= actData["way"] then
                    self:HandleTroopOutActData_(actData)
                elseif "TROOP_DUEL" == actData["type"] then
                    self:HandleTroopDuelActData_(actData)
                end
            end
        end)
    end)
end

function MacroQueueScheduler:HandleTroopFightActData_(actData)
    local troopEntity = BattleMgr.troopMgr.macroQueueTroopMgr:GetTroopEntityById(actData["id"])
    if nil ~= troopEntity and self.queues[troopEntity:GetSide()][1].id == actData["id"] then
        table.remove(self.queues[troopEntity:GetSide()], 1)
        BattleMgr.troopMgr.macroQueueTroopMgr:PerformTroopFight(actData["id"])
    else
        -- 神兵令进入等
    end
end

function MacroQueueScheduler:HandleTroopInActData_(actData)
    local troop = BattleCls.CTroop.new()
    troop:InitWithTroopData(actData["troop"])
    
    assert(#self.queues[troop.side] < BattleConfig.MACRO_QUEUE_LENGTH)
    
    table.insert(self.queues[troop.side], troop)
    
    local troopEntity = BattleMgr.troopMgr.macroQueueTroopMgr:PerformTroopIn(troop, actData["way"])
    if BattleConstants.BMCityState.PEACE == self.cityState then
        troopEntity:Hide()
    end
end

function MacroQueueScheduler:HandleTroopOutActData_(actData)
    local troopEntity = BattleMgr.troopMgr.macroQueueTroopMgr:GetTroopEntityById(actData["id"])
    assert(nil ~= troopEntity)
    
    table.removebyvalue(self.queues[troopEntity:GetSide()], troopEntity:GetData())
    
    BattleMgr.troopMgr.macroQueueTroopMgr:PerformTroopOut(actData["id"], actData["way"], true)
end

function MacroQueueScheduler:HandleTroopDuelActData_(actData)
    local funcChain = FuncChainMgr.GetFuncChain()
    
    local troopEntityDueler = BattleMgr.troopMgr.macroQueueTroopMgr:GetTroopEntityById(actData["troops"][1]["id"])
    local troopEntityAccepter = BattleMgr.troopMgr.macroQueueTroopMgr:GetTroopEntityById(actData["troops"][2]["id"])
    
    funcChain:PushFuncsCallbackLast(
        {function(callback)
            if troopEntityDueler then
                table.removebyvalue(self.queues[troopEntityDueler:GetSide()], troopEntityDueler:GetData())
                BattleMgr.troopMgr.macroQueueTroopMgr:PerformTroopOut(troopEntityDueler:GetId(), BattleConstants.BMTroopInOutWay.DART, false, callback)
            else
                if nil ~= callback then callback() end
            end
        end},
        {function(callback)
            if troopEntityAccepter then
                table.removebyvalue(self.queues[troopEntityAccepter:GetSide()], troopEntityAccepter:GetData())
                BattleMgr.troopMgr.macroQueueTroopMgr:PerformTroopOut(troopEntityAccepter:GetId(), BattleConstants.BMTroopInOutWay.DART, false, callback)
            else
                if nil ~= callback then callback() end
            end
        end}
    )
    
    funcChain:Run(
        function()
            if table.nums(self.duelPerformers) < 2 then
                if not troopEntityDueler then
                    local troop = BattleCls.CTroop.new()
                    troop:InitWithTroopData(actData["troops"][1])
                    troopEntityDueler = BattleMgr.troopMgr.macroQueueTroopMgr:CreateTroopEntity(troop, false)
                end
                if not troopEntityAccepter then
                    local troop = BattleCls.CTroop.new()
                    troop:InitWithTroopData(actData["troops"][2])
                    troopEntityAccepter = BattleMgr.troopMgr.macroQueueTroopMgr:CreateTroopEntity(troop, false)
                end
    
                local idx = math.random(1, 2)
                while self.duelPerformers[idx] do
                    idx = math.random(1, 2)
                end
    
                local duelerDialog, accepterDialog
                if PlayerData.player_lv <= UnLockMgr.FTIP_LEVEL then
                    if troopEntityDueler:GetData().uniqueId == PlayerData.uniqueId then
                        duelerDialog = "city_battle_troop_tip_2"
                    end
                    if troopEntityAccepter:GetData().uniqueId == PlayerData.uniqueId then
                        accepterDialog = "city_battle_troop_tip_2"
                    end
                end
    
                local duelPerformer = BattleCls.CBMDuelPerformer.new()
                duelPerformer:Init(idx, troopEntityDueler, troopEntityAccepter, true, duelerDialog, accepterDialog)
                self.duelPerformers[idx] = duelPerformer
    
                duelPerformer:Run(function()
                    self.duelPerformers[idx] = nil
    
                    BattleMgr.troopMgr.macroQueueTroopMgr:DisposeTroopEntity(troopEntityDueler)
                    BattleMgr.troopMgr.macroQueueTroopMgr:DisposeTroopEntity(troopEntityAccepter)
                end)
            else
                if troopEntityDueler then
                    BattleMgr.troopMgr.macroQueueTroopMgr:DisposeTroopEntity(troopEntityDueler)
                end
                if troopEntityAccepter then
                    BattleMgr.troopMgr.macroQueueTroopMgr:DisposeTroopEntity(troopEntityAccepter)
                end
            end
        end)
end

function MacroQueueScheduler:HandleForceMapData(data)
    local sides = {}

    if nil ~= data["attCount"] then
        self.forceMap[BattleConstants.Side.ATT].num = data["attCount"]
        self.forceMap[BattleConstants.Side.ATT].forces = {}
        for force, num in pairs(data["attForceMap"]) do
            self.forceMap[BattleConstants.Side.ATT].forces[tonumber(force)] = num
        end
    
        table.insert(sides, BattleConstants.Side.ATT)
    end
    
    if nil ~= data["defCount"] then
        self.forceMap[BattleConstants.Side.DEF].num = data["defCount"]
        self.forceMap[BattleConstants.Side.DEF].forces = {}
        for force, num in pairs(data["defForceMap"]) do
            self.forceMap[BattleConstants.Side.DEF].forces[tonumber(force)] = num
        end
    
        table.insert(sides, BattleConstants.Side.DEF)
    end

    BattleMgr.eventDispatcher:Dispatch(BattleConstants.EventType.BATTLE_MACRO_FORCE_MAP_CHANGED, sides)
end

--------------------------------------------------------------

function MacroQueueScheduler:GetForceSide(force)
    if self.forceMap[BattleConstants.Side.ATT].forces[force] then
        return BattleConstants.Side.ATT
    elseif self.forceMap[BattleConstants.Side.DEF].forces[force] then
        return BattleConstants.Side.DEF
    else
        return BattleConstants.Side.NULL
    end
end

return MacroQueueScheduler