local PlayerHaiXiaoFengJuan = class("PlayerHaiXiaoFengJuan", BattleCls.CPlayerCommonSkill)

function PlayerHaiXiaoFengJuan:OnInfoEvent_(eventName, params, callback)
    if "CREATE_VORTEXES" == eventName then
        self:CreateVortexes_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHaiXiaoFengJuan:CreateVortexes_(callback)
    local vortexNum = 0
    local vortexFinishedNum = 0

    local function OnVortexFinished()
        vortexFinishedNum = vortexFinishedNum + 1
        if vortexFinishedNum == vortexNum then
            if nil ~= callback then callback() end
        end
    end

    for _, loc in pairs(self.enemyLocs) do
        DelayCallMgr.DelayCall(function()
            local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
            node:SetFileInfo(self.skillInfo.vortex.file)
            node:SetDragonBones(self.skillInfo.vortex.res)

            local scale = 1 / (ResScaleTable[self.skillInfo.vortex.file] or 1)
            node:SetLocalScale(cc.p(scale, scale))

            local vortex = BattleCls.CDispVortex.new()
            vortex:Init(node, self.skillInfo.vortex.vortexParams.velocity, self.skillInfo.vortex.vortexParams.radius,
                self.skillInfo.vortex.vortexParams.altitude, self.skillInfo.vortex.vortexParams.avatatInProbability,
                self.skillInfo.vortex.vortexParams.seek, self.skillInfo.vortex.vortexParams.gravity)

            local targetEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
            vortex:SetTargetTroops({targetEntity})

            BattleStage.AddNodeToSky(vortex, true)
            vortex:SetPosSandbox(targetEntity:GetPosSandbox())

            DelayCallMgr.DelayCall(function()
                vortex:Stop()

                if vortex:GetAvatarsNum() <= 0 then
                    BattleStage.RemoveNodeFromSky(vortex, true) 
                else
                    vortex:AddEventListener(BattleConstants.EventType.VORTEX_ALL_AVATARS_DEAD, function()
                        BattleStage.RemoveNodeFromSky(vortex, true) 
                    end)
                end

                OnVortexFinished()
            end, self.skillInfo.vortex.vortexParams.duration)

            node:Play()
        end, BattleHelper.GetDelayForTroop(loc, self.skillInfo.hitDelay, self.skillInfo.hitSequence))

        vortexNum = vortexNum + 1
    end
end

return PlayerHaiXiaoFengJuan
