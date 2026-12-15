local PlayerModifyHPMax = class("PlayerModifyHPMax", BattleCls.CPlayerBase)

function PlayerModifyHPMax:Run(act, srcAct)
    assert(iskindof(act, "ActModifyHPMax"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerModifyHPMax:DoRun_(srcAct)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    troopEntity:ChangeHPMax(self.act.hpMax, function()
        self:FinishAct_()
    end)
end

return PlayerModifyHPMax