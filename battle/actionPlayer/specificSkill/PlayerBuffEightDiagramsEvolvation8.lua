local PlayerBuffEightDiagramsEvolvation8 = class("PlayerBuffEightDiagramsEvolvation8", BattleCls.CPlayerBuffEightDiagrams)

function PlayerBuffEightDiagramsEvolvation8:OnInfoEvent_(eventName, params, callback)
    if "CREATE_VORTEXES" == eventName then
        BattleCls.CPlayerHaiXiaoFengJuan.CreateVortexes_(self, callback)
    else
        BattleCls.CPlayerBuffEightDiagrams.OnInfoEvent_(self, eventName, params, callback)
    end
end

return PlayerBuffEightDiagramsEvolvation8