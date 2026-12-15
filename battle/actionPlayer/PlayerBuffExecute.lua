local PlayerBuffExecute = class("PlayerBuffExecute", BattleCls.CPlayerBase)

function PlayerBuffExecute:Run(act)
    assert(iskindof(act, "ActSkill"))

    BattleCls.CPlayerBase.Run(self, act)
end

return PlayerBuffExecute