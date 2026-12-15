local PlayerOccupyCD = class("PlayerOccupyCD", BattleCls.CPlayerBase)

function PlayerOccupyCD:Run(act, srcAct)
    assert(iskindof(act, "ActOccupyCD"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerOccupyCD:DoRun_()
    local playerData = {
        playerName = BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].name,
        playerPic = BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].playerPic,
        forceId = BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].forceId
    }

    BattleUI.ShowOccupyCD(self.act.cd, self.act.cdLeft - (os.clock() - self.act.timestamp) * 1000, playerData, function()
        BattleScheduler.occupying = false
    end)

    BattleScheduler.occupying = true
end

function PlayerOccupyCD:RemoveCD()
    BattleUI.HideOccupyCD()

    BattleScheduler.occupying = false

    self:FinishAct_()
end

return PlayerOccupyCD