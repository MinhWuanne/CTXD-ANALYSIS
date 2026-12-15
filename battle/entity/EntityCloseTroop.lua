local EntityCloseTroop = class("EntityCloseTroop", BattleCls.CEntityTroop)

function EntityCloseTroop:Init(troop, troopDisplayClass)
    BattleCls.CEntityTroop.Init(self, troop, troopDisplayClass or BattleCls.CDispCloseTroop)

    self.goingBackAfterAttack = false
end

function EntityCloseTroop:Dispose()
    self.goingBackAfterAttack = false
    self.goBackArrivedListeners = nil

    BattleCls.CEntityTroop.Dispose(self)
end

function EntityCloseTroop:AddGoBackArrivedListener(listener)
    table.insert(self.goBackArrivedListeners, listener)
end

function EntityCloseTroop:ChargeAndCloseAttack(targetTroopEntity, onStartAttackingFunc, onAttackingFunc, callback)
    local function Charge(callback)
        local targetPos = BattleConfig.GetCloseAttackPos(self, targetTroopEntity)
        self:MoveInSandbox(targetPos, -2, nil, nil, true, callback)
    end
    
    local function Attack(callback)
        if nil ~= onStartAttackingFunc then onStartAttackingFunc() end
        self:GetDisplay():CloseAttack(onAttackingFunc, callback)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFunc(Charge)
    funcChain:PushFunc(Attack)
    funcChain:Run(callback)
end

function EntityCloseTroop:GoBack(callback)
    self.goingBackAfterAttack = true

    local function OnArrived()
        self.goingBackAfterAttack = false

        self:GetDisplay():Idle()

        self:Dispatch(BattleConstants.EventType.CLOSE_ATT_GO_BACK_ARRIVED)

        if nil ~= callback then callback() end
    end

    local targetPos = BattleConfig.GetTroopPos(self:GetLoc())
    self:MoveInSandbox(targetPos, -2, nil, nil, true, OnArrived)
end

return EntityCloseTroop