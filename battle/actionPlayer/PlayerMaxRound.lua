local PlayerMaxRound = class("PlayerMaxRound", BattleCls.CPlayerBase)

function PlayerMaxRound:Run(act, srcAct)
    assert(iskindof(act, "ActMaxRound"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerMaxRound:DoRun_()
    local function FightDecisiveBattle(callback)
        local funcChain = FuncChainMgr.GetFuncChain()

        local funcs = {}
        for _, troopEntity in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
            table.insert(funcs, {function(callback)
                DelayCallMgr.DelayCall(function()
                    if troopEntity:GetSide() == self.act.winSide then
                        if not troopEntity:GetData().isChariot then
                            troopEntity:FightDecisiveBattle(self.act.winnersHP[troopEntity:GetLoc()], callback)
                        else
                            if nil ~= callback then callback() end
                        end
                    else
                        troopEntity:FightDecisiveBattle(0, callback)
                    end
                end, BattleConfig.GetTroopEnterDelay(troopEntity:GetLoc()))
            end})
        end

        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(BattleUI.PlayMaxRound)
    funcChain:PushFunc(FightDecisiveBattle)

    funcChain:Run(function() self:FinishAct_() end)
end

return PlayerMaxRound