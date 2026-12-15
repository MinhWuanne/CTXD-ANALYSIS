local TroopMgr = class("TroopMgr")

function TroopMgr:Start(battleType)
    self.troops = {}
    self.troopNum = 0   -- DONOT use #TroopMgr.troops, which is a map, not an array

    self.fightingTroops = {}
    self.fightingTroops[BattleConstants.Side.ATT] = {}
    self.fightingTroops[BattleConstants.Side.DEF] = {}

    self.troopsWaitingClear = {}

    self.troopsChangingLoc = {}

    if BattleHelper.IsMacroBattleType(battleType) then
        self.macroQueueTroopMgr = BattleCls.CMacroQueueTroopMgr.new()
        self.macroQueueTroopMgr:Start()
    end
end

function TroopMgr:End()
    if nil ~= self.macroQueueTroopMgr then
        self.macroQueueTroopMgr:End()
        self.macroQueueTroopMgr = nil
    end

    for _, troopEntity in pairs(self.troopsWaitingClear) do
        BattleStage.RemoveTroopUI(troopEntity:GetUI())
        BattleStage.RemoveNodeFromUnitLayer(troopEntity:GetDisplay(), false)
        troopEntity:Dispose()
    end
    self.troopsWaitingClear = nil
    
    for _, troopEntity in pairs(self.troops) do
        BattleStage.RemoveTroopUI(troopEntity:GetUI())
        BattleStage.RemoveNodeFromUnitLayer(troopEntity:GetDisplay(), false)
        troopEntity:Dispose()
    end
    self.troops = nil
    self.troopNum = 0

    self.troopsChangingLoc = nil

    self.fightingTroops = nil
end

function TroopMgr:Update(delta)
    for _, troopEntity in pairs(self.troops) do
        troopEntity:Update(delta)
    end

    for _, troopEntity in pairs(self.troopsWaitingClear) do
        troopEntity:Update(delta)
    end

    if nil ~= self.macroQueueTroopMgr then
        self.macroQueueTroopMgr:Update(delta / BattleMgrCur.GetBattleRatio())
    end
end

function TroopMgr:CreateAllTroops(waitEnterBattlefield, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    local troopEntity
    for _, side in pairs({BattleConstants.Side.ATT, BattleConstants.Side.DEF}) do
        for _, troop in pairs(BattleScheduler.battle.sidesInfo[side].troops) do
            funcChain:PushFunc(function(callback)
                troopEntity = self:CreateTroopEntity(troop)
                if waitEnterBattlefield then
                    troopEntity:WaitEnterBattlefield()
                end
                DelayCallMgr.DelayCall(callback, DelayCallMgr.NEXT_FRAME)
            end)
        end
    end

    funcChain:Run(function()
        for _, troopEntity in pairs(self.troops) do
            troopEntity:InitBuffsLinkings()
        end
        if nil ~= callback then callback() end
    end)
end

function TroopMgr:InitFightingTroopsData(side)
    self.fightingTroops[side] = {}

    for loc, troopEntity in pairs(self.troops) do
        if BattleConfig.GetSide(loc) == side then
            table.insert(self.fightingTroops[side], troopEntity)
        end
    end
end

function TroopMgr:CreateTroopEntity(troop)
    local troopEntity = nil
    if troop.isChariot then
        troopEntity = BattleCls.CEntityChariotTroop.new()
    else
        if "xuchu" == troop.heroPic then
            troopEntity = BattleCls.CEntityXuChuTroop.new()
        elseif "zhugeliang" == troop.heroPic then
            troopEntity = BattleCls.CEntityZhuGeLiangTroop.new()
        else
            if troop.isRangeTroop then
                troopEntity = BattleCls.CEntityRangeTroop.new()
            else
                troopEntity = BattleCls.CEntityCloseTroop.new()
            end
        end
    end
    troopEntity:Init(troop)
    troopEntity:InitBuffsStatus()

    self.troops[troop.loc] = troopEntity
    self.troopNum = self.troopNum + 1

    if troop.isChariot and troopEntity:GetDisplay().flying then
        BattleStage.AddNodeToSky(troopEntity:GetDisplay(), true)
    else
        BattleStage.AddNodeToUnitLayer(troopEntity:GetDisplay(), true)
    end
    BattleStage.AddTroopUI(troopEntity:GetUI())

    troopEntity:AddEventListener(BattleConstants.EventType.TROOP_HP_CHANGED, BattleUI.OnTroopHPChanged)
    troopEntity:AddEventListener(BattleConstants.EventType.TROOP_DAMAGE_REDUCED, BattleUI.OnTroopDamageReduced)
    troopEntity:AddEventListener(BattleConstants.EventType.TROOP_HP_MAX_CHANGED, BattleUI.OnTroopHPMaxChanged)

    troopEntity:SetPosSandbox(BattleConfig.GetTroopPos(troopEntity:GetLoc()))

    return troopEntity
end

function TroopMgr:DisposeTroopEntity(loc)
    local troopEntity = self:GetTroopEntityByLoc(loc)
    if nil ~= troopEntity then
        table.removebyvalue(self.fightingTroops[troopEntity:GetData().side], troopEntity)

        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_HP_CHANGED, BattleUI.OnTroopHPChanged)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DAMAGE_REDUCED, BattleUI.OnTroopDamageReduced)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_HP_MAX_CHANGED, BattleUI.OnTroopHPMaxChanged)

        local function DoDispose()
            BattleStage.RemoveTroopUI(troopEntity:GetUI())
            if troopEntity:GetData().isChariot and troopEntity:GetDisplay().flying then
                BattleStage.RemoveNodeFromSky(troopEntity:GetDisplay(), false)
            else
                BattleStage.RemoveNodeFromUnitLayer(troopEntity:GetDisplay(), false)
            end
            troopEntity:Dispose()
        end

        if 0 == troopEntity:GetDisplay().beingHittedNum then
            DoDispose()
        
        else
            table.insert(self.troopsWaitingClear, troopEntity)

            local function OnTroopDieFinished()
                troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DIE_FINISHED, OnTroopDieFinished)
                DoDispose()
                table.remove(self.troopsWaitingClear, table.indexof(self.troopsWaitingClear, troopEntity))
            end

            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_DIE_FINISHED, OnTroopDieFinished)
        end

        self.troops[loc] = nil
        self.troopNum = self.troopNum - 1
    end
end

function TroopMgr:PreChangeTroopLoc(originalLoc, newLoc)
    assert(nil == self.troops[newLoc])
    self.troopsChangingLoc[newLoc] = originalLoc
end

function TroopMgr:GetTroopEntityByLoc(loc)
    return self.troops[loc] or self.troops[self.troopsChangingLoc[loc]]
end

function TroopMgr:GetAllTroopEntities()
    return self.troops
end

function TroopMgr:GetTroopEntitysBySide(side)
    local troops = {}
    for loc,troop in pairs(self.troops) do
        if troop:GetData().side == side then
            troops[#troops + 1] = troop
        end
    end
    return troops
end

function TroopMgr:ClearDeadTroops()
    local troopLocsOfDied = {}
    for _, troopEntity in pairs(self.troops) do
        if troopEntity:GetData().dead then
            table.insert(troopLocsOfDied, troopEntity:GetLoc())
        end
    end
    
    for _, loc in pairs(troopLocsOfDied) do
        self:DisposeTroopEntity(loc)
    end

    return troopLocsOfDied
end

function TroopMgr:UpdeteTroopsOfLocChanged()
    if nil ~= next(self.troopsChangingLoc) then
        local troopLocsOfLocChanged = {}
        for newLoc, originalLoc in pairs(self.troopsChangingLoc) do
            if nil ~= self.troops[originalLoc] then -- not disposed
                self.troops[newLoc] = self.troops[originalLoc]
                self.troops[originalLoc] = nil

                table.insert(troopLocsOfLocChanged, newLoc)
            end
        end
        self.troopsChangingLoc = {}

        return troopLocsOfLocChanged
    
    else
        return {}
    end
end

return TroopMgr