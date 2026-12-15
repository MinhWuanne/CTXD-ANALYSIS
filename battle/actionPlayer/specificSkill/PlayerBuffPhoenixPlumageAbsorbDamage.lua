local PlayerBuffPhoenixPlumageAbsorbDamage = class("PlayerBuffPhoenixPlumageAbsorbDamage", BattleCls.CPlayerDamageTransferBridge)

function PlayerBuffPhoenixPlumageAbsorbDamage:Run(act, srcAct)
    assert(iskindof(act, "ActSkill"))

    BattleCls.CPlayerDamageTransferBridge.Run(self, act, srcAct)
end

function PlayerBuffPhoenixPlumageAbsorbDamage:DoRun_(srcAct)
    self.troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    self.troopDisplay = self.troopEntity:GetDisplay()
    self.hero = self.troopDisplay:GetHero()

    self.targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop)
    self.targetTroopDisplay = self.targetTroopEntity:GetDisplay()
    self.targetHero = self.targetTroopDisplay:GetHero()

    BattleCls.CPlayerDamageTransferBridge.DoRun_(self, srcAct)
end

function PlayerBuffPhoenixPlumageAbsorbDamage:SetSkillInfo_()
    self.skillInfo = BattleHelper.GetSkillInfo(self.act.skillType, self.act.skillId, self.troopEntity:GetData().type)
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId

    self.skillInfo.controlMultiHitByPlayer = true
end

function PlayerBuffPhoenixPlumageAbsorbDamage:DoHitOnce_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.targetTroopDisplay:PlayEffectsForPartsByConfig(self.skillInfo.shielderForOther, self.act.srcId)
            self.troopEntity:ResistDamageForOther(self.targetTroopDisplay, 1 == self.multiHitCur, function(buffCmd)
                return BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE == buffCmd.status
            end, callback)
        end},
        {function(callback)
            BattleCls.CPlayerDamageTransferBridge.DoHitOnce_(self, callback)
        end})

    funcChain:Run(callback)
end

return PlayerBuffPhoenixPlumageAbsorbDamage