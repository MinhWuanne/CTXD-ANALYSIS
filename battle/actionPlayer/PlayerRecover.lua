local PlayerRecover = class("PlayerRecover", BattleCls.CPlayerBase)

function PlayerRecover:Run(act, srcAct, revive)
    assert(iskindof(act, "ActRecover"))

    if nil == revive then revive = false end

    BattleCls.CPlayerBase.Run(self, act, srcAct, revive)
end

function PlayerRecover:DoRun_(srcAct, revive)
    local function OnRecovered()
        self:FinishAct_()
    end

    local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)

    if not troopEntity:GetData().dead then
        if true == revive then
            troopEntity:Revive(self.act.recover, OnRecovered)
        else
            troopEntity:Recover(self.act.recover, OnRecovered)
        end
    
    else
        OnRecovered()
    end
end

return PlayerRecover