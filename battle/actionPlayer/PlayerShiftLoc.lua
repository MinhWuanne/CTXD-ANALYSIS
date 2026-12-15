local PlayerShiftLoc = class("PlayerShiftLoc", BattleCls.CPlayerBase)

function PlayerShiftLoc:Run(act, srcAct, moveFunc)
    assert(iskindof(act, "ActShiftLoc"))

    BattleCls.CPlayerBase.Run(self, act, srcAct, moveFunc)
end

function PlayerShiftLoc:DoRun_(srcAct, moveFunc)
    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    local function OnMoveOver()
        self:FinishAct_()
    end

    if nil ~= moveFunc then
        troopEntity:ChangeLoc(self.act.newLoc, false)
        moveFunc(troopEntity, OnMoveOver)
    else
        troopEntity:ChangeLoc(self.act.newLoc, true, OnMoveOver)
    end
end

return PlayerShiftLoc