local PlayerBaiHuHuShen = class("PlayerBaiHuHuShen", BattleCls.CPlayerDamageTransferBridge)

function PlayerBaiHuHuShen:Run(act, srcAct)
    assert(iskindof(act, "ActSkill"))

    BattleCls.CPlayerDamageTransferBridge.Run(self, act, srcAct)
end

function PlayerBaiHuHuShen:DoRun_(srcAct)
    self.troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    self.troopDisplay = self.troopEntity:GetDisplay()
    self.hero = self.troopDisplay:GetHero()

    self.targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop)
    self.targetTroopDisplay = self.targetTroopEntity:GetDisplay()
    self.targetHero = self.targetTroopDisplay:GetHero()

    BattleCls.CPlayerDamageTransferBridge.DoRun_(self, srcAct)
end

function PlayerBaiHuHuShen:SetSkillInfo_()
    self.skillInfo = BattleHelper.GetSkillInfo(self.act.skillType, self.act.skillId, self.troopEntity:GetData().type)
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId

    self.skillInfo.controlMultiHitByPlayer = true
end

function PlayerBaiHuHuShen:DoHitOnce_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.targetTroopDisplay:PlayEffectsForPartsByConfig(self.skillInfo.shielderForOther, self.act.srcId)
            self.troopEntity:ResistDamageForOther(self.targetTroopDisplay, 1 == self.multiHitCur, function(buffCmd)
                return BattleConstants.BuffCmdStatusType.SHIELDER_WHITE_TIGER == buffCmd.status
            end, callback)
        end},
        {function(callback)
            BattleCls.CPlayerDamageTransferBridge.DoHitOnce_(self, callback)
        end})

    funcChain:Run(callback)

    if 1 == self.multiHitCur then
        AudioMgr.PlaySound(self.skillInfo.sound)

        local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SKILL_NAME)
        textNode:Show(self.hero:GetShowTextPos(), self.skillInfo.skillName, 2, self.hero, nil)
    end
end

return PlayerBaiHuHuShen