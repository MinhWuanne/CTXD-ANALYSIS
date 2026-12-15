local PlayerEvade = class("PlayerEvade", BattleCls.CPlayerMultiHitSupported)

function PlayerEvade:Run(act, srcAct)
    assert(iskindof(act, "ActEvade"))

    BattleCls.CPlayerMultiHitSupported.Run(self, act, srcAct)
end

function PlayerEvade:DoHitOnce_(callback)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    troopEntity:Evade(callback)
end

return PlayerEvade