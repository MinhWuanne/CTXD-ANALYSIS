local PlayerTianShengLiZhi = class("PlayerTianShengLiZhi", BattleCls.CPlayerCommonSkill)

function PlayerTianShengLiZhi:OnInfoEvent_(eventName, params, callback)
    if "shoot" == eventName then
        self:PlayShots_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerTianShengLiZhi:PlayShots_(callback)
    local shotDelays = {0, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7}
    local hitPlayer = self.hitPlayers[self.act.targetTroop][1]
    hitPlayer:SetMultiHit(#shotDelays, nil)

    self.skillInfo.attackerPosAbsolute = self.troopDisplay:GetPosSandbox()

    local shotFromPos = self.troopDisplay:GetPosRoot(nil, BattleConfig.Troop.TROOP_HEIGHT)
    local targetTroopDisplay = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop):GetDisplay()

    for i = 1, #shotDelays do
        DelayCallMgr.DelayCall(function()
            local lightStreak = BattleCls.CEffLightStreak.new()
            lightStreak:Init(nil, cc.c3b(255, 103, 240), 0.3, 10, 1500, 0, 0.2)
            local shotToPos = targetTroopDisplay:GetWorldPosSandbox(cc.p(math.random(-50, 50), math.random(-50, 50)))
            shotToPos = BattleStage.PosPerspectiveToRoot(BattleStage.CalcPosPerspective(shotToPos, 40))
            lightStreak:FlyWithPosPerspective(shotFromPos, shotToPos, function()
                self:RunSpecificHitForHitPlayersOfRunning_("hittedShot")
                if 1 == i then
                    targetTroopDisplay:PlayEffectsByConfig(self.skillInfo.troopHitted)
                end
            end)
        end, shotDelays[i])
    end

    if nil ~= callback then callback() end
end

--function PlayerTianShengLiZhi:PlayBuff_(act, callback)
--    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
--    node:SetFileInfo("Data/Art/DragonBones/battle/skill/TianShengLiZhi/tianshenglizhi.xml")
--    node:SetDragonBones("export/tianshenglizhi.xiaoqiao-png.aixin-fei/xin")

--    local heart = BattleCls.CEffParaCurve.new()
--    heart:Init(node, 400, false)
--    heart.updateScale = true

--    heart:Fly(
--        BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(act.srcTroop):GetDisplay():GetWorldPosSandbox(), 40,
--        self.troopDisplay:GetWorldPosSandbox(), 40, callback)
--end

return PlayerTianShengLiZhi