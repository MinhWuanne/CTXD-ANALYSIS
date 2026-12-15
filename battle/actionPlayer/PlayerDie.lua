local PlayerDie = class("PlayerDie", BattleCls.CPlayerBase)

function PlayerDie:Run(act, srcAct, damage, crit, extraDamage, specialEffects, attackerPos, dieParams)
    assert(iskindof(act, "ActDie"))

    if nil == damage then damage = 0 end
    if nil == crit then crit = false end
    if nil == extraDamage then extraDamage = 0 end
    if nil == specialEffects then specialEffects = {} end
    if nil == dieParams then dieParams = {} end

    BattleCls.CPlayerBase.Run(self, act, srcAct, damage, crit, extraDamage, specialEffects, attackerPos, dieParams)
end

function PlayerDie:DoRun_(srcAct, damage, crit, extraDamage, specialEffects, attackerPos, dieParams)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    if not troopEntity:GetData().dead then  -- for server bug
        troopEntity:Die(damage, crit, extraDamage, table.mergeArray(specialEffects, self.act.specialEffects), attackerPos, dieParams, true)
    end

    local function IsKillerSP(act)
        return BattleConstants.ActType.SP == act.type and not act.started
    end

    local acts = self.act:SearchActChildren(IsKillerSP)
    if #acts > 0 then
        self:PlayChildAct_(acts[1])
        self:WaitAllChildActFinishedAndFinishSelf_()
    else
        self:FinishAct_()
    end
end

return PlayerDie