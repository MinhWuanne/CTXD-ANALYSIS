local PlayerLinkDamageTransfer = class("PlayerLinkDamageTransfer", BattleCls.CPlayerDamageTransferBridge)

function PlayerLinkDamageTransfer:Run(act, srcAct)
    assert(iskindof(act, "ActLink"))
    
    BattleCls.CPlayerDamageTransferBridge.Run(self, act, srcAct)
end

function PlayerLinkDamageTransfer:DoHitOnce_(callback)
    if nil == next(self.hitPlayers) then
        if nil ~= callback then callback() end
        return
    end

    local troopEntity = BattleMgrCur.troopMgr:GetTroopEntityByLoc(self.act.srcTroop)
    
    local funcs = {}
    local funcChain = FuncChainMgr:GetFuncChain()
    
    if nil == self.linkTrunkLoc then
        self.linkTrunkLoc = self.hitPlayers[math.random(1, #self.hitPlayers)].act.srcTroop
    end
    
    for _, hitPlayer in pairs(self.hitPlayers) do
        table.insert(funcs, {function(callback)
            local function DoHitOnce(callback)
                BattleStage.AddTroopUpModal(hitPlayer.act.srcTroop)
                hitPlayer:HitOnce(callback)
            end
    
            local linkingPlayer
            for _, player in pairs(troopEntity.buffLinkingPlayers) do
                if  player.buffCmd.buff.uId == self.act.uId and
                    player.buffCmd.linking == self.act.linkType and
                    -- player.buffCmd.to == hitPlayer.act.srcTroop
                    player.toTroopEntity == BattleMgrCur.troopMgr:GetTroopEntityByLoc(hitPlayer.act.srcTroop)
                then
                    linkingPlayer = player
                    break
                end
            end
    
            if nil ~= linkingPlayer then
                local fromTroopEntity = nil
--              if linkingPlayer.buffCmd.to ~= self.linkTrunkLoc then
--                  fromTroopEntity = BattleMgrCur.troopMgr:GetTroopEntityByLoc(self.linkTrunkLoc)
--              end
                    
                linkingPlayer:PlayLinking(function()
                    DoHitOnce(callback)
                end, fromTroopEntity)
    
            else
                DoHitOnce(callback)
            end
        end})
    end
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

return PlayerLinkDamageTransfer