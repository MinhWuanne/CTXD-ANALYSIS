local PlayerYuXiHuShen = class("PlayerYuXiHuShen", BattleCls.CPlayerDamageTransferBridge)

function PlayerYuXiHuShen:Run(act, srcAct)
    assert(iskindof(act, "ActSkill"))

    BattleCls.CPlayerDamageTransferBridge.Run(self, act, srcAct)
end

function PlayerYuXiHuShen:DoRun_(srcAct)
    self.troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    self.troopDisplay = self.troopEntity:GetDisplay()
    self.hero = self.troopDisplay:GetHero()

    self.targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop)
    self.targetTroopDisplay = self.targetTroopEntity:GetDisplay()
    self.targetHero = self.targetTroopDisplay:GetHero()

    BattleCls.CPlayerDamageTransferBridge.DoRun_(self, srcAct)
end

function PlayerYuXiHuShen:SetSkillInfo_()
    self.skillInfo = BattleHelper.GetSkillInfo(self.act.skillType, self.act.skillId, self.troopEntity:GetData().type)
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId

    self.skillInfo.controlMultiHitByPlayer = true
end

function PlayerYuXiHuShen:DoHitOnce_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.troopDisplay:PlayEffectsForPartsByConfig(self.skillInfo.shielder, self.act.srcId)
            BattleStage.AddTroopUpModal(self.act.targetTroop)
            self.targetTroopEntity:ResistDamageForOther(self.troopEntity, 1 == self.multiHitCur, function(buffCmd)
                return BattleConstants.BuffCmdStatusType.SEAL == buffCmd.status
            end, callback)
        end},
        {function(callback)
            BattleCls.CPlayerDamageTransferBridge.DoHitOnce_(self, callback)
        end})

    funcChain:Run(callback)

    if 1 == self.multiHitCur then
        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SKILL_NAME)
        textNode:Show(self.hero:GetShowTextPos(), self.skillInfo.skillName, 2, self.hero, nil)
    end
end

return PlayerYuXiHuShen