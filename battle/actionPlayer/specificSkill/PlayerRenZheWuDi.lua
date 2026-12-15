local PlayerRenZheWuDi = class("PlayerRenZheWuDi", BattleCls.CPlayerDamageTransferBridge)

function PlayerRenZheWuDi:Run(act, srcAct)
    assert(iskindof(act, "ActSkill"))

    BattleCls.CPlayerDamageTransferBridge.Run(self, act, srcAct)
end

function PlayerRenZheWuDi:DoRun_(srcAct)
    self.troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    self.troopDisplay = self.troopEntity:GetDisplay()
    self.hero = self.troopDisplay:GetHero()

    self.targetTroopEntities = {}
    for _, act in pairs(self.act.childActs) do
        if BattleConstants.ActType.REMOVE_BUFF == act.type then
            table.insert(self.targetTroopEntities, BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(act.srcTroop))
        end
    end

    BattleCls.CPlayerDamageTransferBridge.DoRun_(self, srcAct)
end

function PlayerRenZheWuDi:SetSkillInfo_()
    self.skillInfo = BattleHelper.GetSkillInfo(self.act.skillType, self.act.skillId, self.troopEntity:GetData().type)
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId

    self.skillInfo.controlMultiHitByPlayer = true
end

function PlayerRenZheWuDi:DoHitOnce_(callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.troopDisplay:PlayEffectsForPartsByConfig(self.skillInfo.shielder, self.act.srcId)

            local funcChain = FuncChainMgr.GetFuncChain()
            local funcs = {}

            for _, targetTroopEntity in pairs(self.targetTroopEntities) do
                table.insert(funcs, {function(callback)
                    BattleStage.AddTroopUpModal(targetTroopEntity:GetLoc())
                    targetTroopEntity:ResistDamageForOther(self.troopEntity, 1 == self.multiHitCur, function(buffCmd)
                        return  BattleConstants.BuffCmdStatusType.SWORD_MALE == buffCmd.status or
                                BattleConstants.BuffCmdStatusType.SWORD_FEMALE == buffCmd.status
                    end, callback)
                end})
            end

            funcChain:PushFuncsCallbackLast(unpack(funcs))
            funcChain:Run(callback)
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

return PlayerRenZheWuDi