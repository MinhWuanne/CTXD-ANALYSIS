local PlayerHouYiSheRi = class("PlayerHouYiSheRi", BattleCls.CPlayerCommonSkill)

function PlayerHouYiSheRi:DoRun_()
    local troopEntity
    self.allEnemyLocs = BattleConfig.GetLocsOfSide(1 - self.side)
    for i = #self.allEnemyLocs, 1, -1 do
        troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.allEnemyLocs[i])
        if nil == troopEntity or troopEntity:GetData().dead then
            table.remove(self.allEnemyLocs, i)
        end
    end

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerHouYiSheRi:OnInfoEvent_(eventName, params, callback)
    if "effects_on_all_enemies" == eventName then
        self:AddEffectToAllEnemies_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHouYiSheRi:AddEffectToAllEnemies_(callback)
    local funcs = {}

    for _, loc in pairs(self.allEnemyLocs) do
        local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
        table.insert(funcs, {function(callback)
            troopEntity:GetDisplay():PlayEffectsForPartsByConfig(self.skillInfo.effectsOnAllEnemies, BattleConstants.TROOP_LOC_NONE, BattleConstants.FUNCTION_NIL, callback)
        end})
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerHouYiSheRi:ShowModal_(callback)
    local troopsLocUpModal = table.mergeArray(table.mergeArray(table.copy(self.friendLocs), self.allEnemyLocs), {self.act.srcTroop})
    BattleStage.ShowModal(troopsLocUpModal,callback)
end

return PlayerHouYiSheRi