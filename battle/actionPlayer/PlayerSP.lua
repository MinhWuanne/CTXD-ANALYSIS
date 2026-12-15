local PlayerSP = class("PlayerSP", BattleCls.CPlayerBase)

function PlayerSP:Run(act, srcAct)
    assert(iskindof(act, "ActSP"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerSP:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    local troopKilledLoc = BattleConstants.TROOP_LOC_NONE
    if nil ~= self.act.parentAct and BattleConstants.ActType.DIE == self.act.parentAct.type then
        troopKilledLoc = self.act.parentAct.srcTroop
    end
    
    local funcChain = FuncChainMgr.GetFuncChain()

    local funcs = {}
    if troopEntity:GetData().casting and troopEntity:GetData().sp + self.act.deltaSP < 100 then
        table.insert(funcs, {function(callback)
            troopEntity:QuitUltimateSkillCasting(true, callback)
        end})
    end
    table.insert(funcs, {function(callback)
        troopEntity:ChangeSP(self.act.deltaSP, troopKilledLoc, function()
            self:RunLeftChildActs_(BattleConstants.TroopSequence.SYNC, nil, callback)
        end)
    end})

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(BattleCls.CPlayerBase.FinishAct_, self)
end

return PlayerSP