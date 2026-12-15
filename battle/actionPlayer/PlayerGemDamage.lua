local PlayerGemDamage = class("PlayerGemDamage", BattleCls.CPlayerMultiHitSupported)

function PlayerGemDamage:Run(act, srcAct)
    assert(iskindof(act, "ActGemDamage"))

    BattleCls.CPlayerMultiHitSupported.Run(self, act, srcAct)
end

function PlayerGemDamage:DoHitOnce_(callback)
    local troopDisp = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop):GetDisplay()
    troopDisp:GemDamage(callback)
end

return PlayerGemDamage