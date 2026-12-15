local MacroQueueTroopMgr = class("MacroQueueTroopMgr")

function MacroQueueTroopMgr:Start()
    self.troops = {}        -- only for update
                            -- in this array, some troops can own a same troop id
    
    self.troops_id = {}     -- only troops in queue or fighting are in this map, troops in duels are not
    self.troops_loc = {}

    self.onTroopLocChangedFunc = function(troopEntity, oldLoc, newLoc)
        if BattleConstants.TROOP_LOC_NONE ~= oldLoc then
            assert(self.troops_loc[oldLoc] == troopEntity)
            self.troops_loc[oldLoc] = nil
        end

        if BattleConstants.TROOP_LOC_NONE ~= newLoc then
            self.troops_loc[newLoc] = troopEntity
        end
    end

    self:HandleMyTroopQueueState_()
end

function MacroQueueTroopMgr:End()
    for _, troopEntity in pairs(self.troops) do
        self:DisposeTroopEntity(troopEntity)
    end

    self.troops = nil
    self.troops_id = nil
    self.troops_loc = nil

    self.onTroopLocChangedFunc = nil;
end

function MacroQueueTroopMgr:Update(delta)
    for _, troopEntity in pairs(self.troops) do
        troopEntity:Update(delta)
    end
end

function MacroQueueTroopMgr:CreateTroopEntity(troop, register)
    local troopEntity = BattleCls.CBMEntityTroop.new()
    troopEntity:Init(troop)

    table.insert(self.troops, troopEntity)

    if false ~= register then
        self.troops_id[troop.id] = troopEntity

        if BattleConstants.TROOP_LOC_NONE ~= troop.loc then
            self.troops_loc[troop.loc] = troopEntity
        end
    end

    BattleStage.AddNodeToUnitLayer(troopEntity:GetDisplay(), true)
--    troopEntity:GetDisplay():SetRenderLayer(-1)
    BattleStage.AddTroopUI(troopEntity:GetUI())

    troopEntity:AddEventListener(BattleConstants.EventType.TROOP_LOC_CHANGED, self.onTroopLocChangedFunc)

    troopEntity:SetPosSandbox(BattleConfig.GetTroopPos(troopEntity:GetLoc()))
    
    return troopEntity
end

function MacroQueueTroopMgr:DisposeTroopEntity(troopEntity)
    troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_LOC_CHANGED, self.onTroopLocChangedFunc)

    BattleStage.RemoveTroopUI(troopEntity:GetUI())
    BattleStage.RemoveNodeFromUnitLayer(troopEntity:GetDisplay(), false) 
    
    if troopEntity == self.troops_id[troopEntity:GetId()] then
        self.troops_id[troopEntity:GetId()] = nil
    end
    if troopEntity == self.troops_loc[troopEntity:GetLoc()] then
        self.troops_loc[troopEntity:GetLoc()] = nil
    end

    table.removebyvalue(self.troops, troopEntity)

    troopEntity:Dispose()
end

------------------------------------------------------------

function MacroQueueTroopMgr:GetAllTroopEntities()
    return self.troops
end

function MacroQueueTroopMgr:GetTroopEntityById(troopId)
    return self.troops_id[troopId]
end

function MacroQueueTroopMgr:GetTroopEntityByLoc(troopId)
    return self.troops_loc[troopId]
end

------------------------------------------------------------

function MacroQueueTroopMgr:PerformTroopIn(troop, way, callback)
    assert(nil == self:GetTroopEntityById(troop.id))

    local loc = self:GetTroopInLoc_(troop.side)
    assert(BattleConstants.TROOP_LOC_NONE ~= loc)
    troop.loc = loc

    local troopEntity = self:CreateTroopEntity(troop)

    troopEntity:SetPosSandbox(BattleConfig.GetTroopPos(troopEntity:GetLoc()))

    if troop.uniqueId == PlayerData.uniqueId then
        troopEntity:JoinBattleHighlight(way, function()
--            troopEntity:ShowInQueueState()
            if nil ~= callback then callback() end
        end)
    else
        troopEntity:JoinBattle(way, callback)
    end

    return troopEntity
end


function MacroQueueTroopMgr:PerformTroopOut(troopId, way, autoDispose, callback)
    local troopEntity = self:GetTroopEntityById(troopId)
    assert(nil ~= troopEntity)

    self.troops_id[troopEntity:GetId()] = nil

    if troopEntity:GetData().uniqueId == PlayerData.uniqueId then
--        troopEntity:HideInQueueState()
    end

    local originalLoc = troopEntity:GetLoc()
    troopEntity:ChangeLoc(BattleConstants.TROOP_LOC_NONE, false)

    troopEntity:LeaveBattle(way, function()
        if false ~= autoDispose then
            self:DisposeTroopEntity(troopEntity)
        end

        if nil ~= callback then callback() end
    end)

    self:CoverFreeLoc_(originalLoc)
end

function MacroQueueTroopMgr:PerformTroopFight(troopId, callback)
    self:PerformTroopOut(troopId, BattleConstants.BMTroopInOutWay.FIGHTING, callback)
end

------------------------------------------------------------

function MacroQueueTroopMgr:CoverFreeLoc_(freeLoc)
    assert(nil == self.troops_loc[freeLoc], freeLoc)

    local side = BattleConfig.GetSide(freeLoc)
    local column = BattleConfig.GetColumn(freeLoc)
    local troopToCoverOriginalLoc = BattleConstants.TROOP_LOC_NONE
    for _, troopEntity in pairs(self.troops) do
        if troopEntity:GetSide() == side then
            troopToCoverOriginalLoc = troopEntity:GetLoc()

            if troopToCoverOriginalLoc > freeLoc and BattleConfig.GetColumn(troopToCoverOriginalLoc) == column then
                troopEntity:ChangeLoc(freeLoc, true)
                self:CoverFreeLoc_(troopToCoverOriginalLoc)

                break
            end
        end
    end
end

function MacroQueueTroopMgr:GetTroopInLoc_(side)
    local loc = nil
    for i = 1, BattleConfig.MACRO_QUEUE_LENGTH do
        loc = BattleConfig.GetQueueLoc(i, side)
        if nil == self.troops_loc[loc] then
            return loc
        end
    end

    return BattleConstants.TROOP_LOC_NONE
end

function MacroQueueTroopMgr:HandleMyTroopQueueState_()
    for _, troopEntity in pairs(self.troops_id) do
        if troopEntity:GetData().uniqueId == PlayerData.uniqueId then
--            troop:ShowInQueueState()
        end 
    end
end

return MacroQueueTroopMgr
