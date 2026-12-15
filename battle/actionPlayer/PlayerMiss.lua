local PlayerMiss = class("PlayerMiss", BattleCls.CPlayerMultiHitSupported)

function PlayerMiss:Run(act, srcAct)
    assert(iskindof(act, "ActMiss"))

    BattleCls.CPlayerMultiHitSupported.Run(self, act, srcAct)
end

function PlayerMiss:DoHitOnce_(callback)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    troopEntity:Miss(callback)
end

return PlayerMiss