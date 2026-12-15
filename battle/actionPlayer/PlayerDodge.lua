local PlayerDodge = class("PlayerDodge", BattleCls.CPlayerMultiHitSupported)

function PlayerDodge:Run(act, srcAct)
    assert(iskindof(act, "ActDodge"))

    BattleCls.CPlayerMultiHitSupported.Run(self, act, srcAct)
end

function PlayerDodge:DoHitOnce_(callback)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    troopEntity:Dodge(callback)
end

return PlayerDodge