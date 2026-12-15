local Battle = class("Battle")

function Battle:Init(data, battleType)
    self.battleId = data["battleId"]
    self.type = battleType

    self.sidesInfo = {}

    local troop = nil
    local battleBuff = nil
    self.sidesInfo[BattleConstants.Side.ATT] = {}
    self.sidesInfo[BattleConstants.Side.ATT].name = data["attName"]
    self.sidesInfo[BattleConstants.Side.ATT].hpMax = data["attMaxHp"]
    self.sidesInfo[BattleConstants.Side.ATT].forceId = data["attForceId"]
    self.sidesInfo[BattleConstants.Side.ATT].uniqueId = data["attId"] or ""
    self.sidesInfo[BattleConstants.Side.ATT].armyId = data["attArmyId"] or 0
    self.sidesInfo[BattleConstants.Side.ATT].playerLv = data["attLevel"] or 1
    self.sidesInfo[BattleConstants.Side.ATT].fightPower = data["attFightPower"] or 0
    self.sidesInfo[BattleConstants.Side.ATT].playerPic = data["attPic"] or ""
    self.sidesInfo[BattleConstants.Side.ATT].chiefHeroName = data["attCaptainName"] or ""
    self.sidesInfo[BattleConstants.Side.ATT].isDuplicate = data["attDuplicateArmy"] or false
    self.sidesInfo[BattleConstants.Side.ATT].killNum = data["attKillNum"] or 0
    self.sidesInfo[BattleConstants.Side.ATT].headframe = data["attHeadframe"] or ""

    self.sidesInfo[BattleConstants.Side.ATT].troops = {}
    for _, troopInfo in pairs(data["attacker"]) do
        troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(troopInfo)
        self:AddTroop(troop)
    end
    if data["attChariot"] then
        troop = BattleCls.CTroop.new()
        troop:InitWithChariotData(data["attChariot"])
        self:AddTroop(troop)
    end
    self.sidesInfo[BattleConstants.Side.ATT].battleBuffs = {}
    for _, data in pairs(data["attTroopBuffList"]) do
        battleBuff = BattleCls.CBattleBuff.new()
        battleBuff:Init(data)
        table.insert(self.sidesInfo[BattleConstants.Side.ATT].battleBuffs, battleBuff)
    end
    self.sidesInfo[BattleConstants.Side.ATT].preAttacker = BattleConstants.TROOP_LOC_NONE

    self.sidesInfo[BattleConstants.Side.DEF] = {}
    self.sidesInfo[BattleConstants.Side.DEF].name = data["defName"]
    self.sidesInfo[BattleConstants.Side.DEF].hpMax = data["defMaxHp"]
    self.sidesInfo[BattleConstants.Side.DEF].forceId = data["defForceId"]
    self.sidesInfo[BattleConstants.Side.DEF].uniqueId = data["defId"] or ""
    self.sidesInfo[BattleConstants.Side.DEF].armyId = data["defArmyId"] or 0
    self.sidesInfo[BattleConstants.Side.DEF].playerLv = data["defLevel"] or 1
    self.sidesInfo[BattleConstants.Side.DEF].fightPower = data["defFightPower"] or 0
    self.sidesInfo[BattleConstants.Side.DEF].playerPic = data["defPic"] or ""
    self.sidesInfo[BattleConstants.Side.DEF].chiefHeroName = data["defCaptainName"] or ""
    self.sidesInfo[BattleConstants.Side.DEF].isDuplicate = data["defDuplicateArmy"] or false
    self.sidesInfo[BattleConstants.Side.DEF].killNum = data["defKillNum"] or 0
    self.sidesInfo[BattleConstants.Side.DEF].headframe = data["defHeadframe"] or ""
    self.sidesInfo[BattleConstants.Side.DEF].troops = {}
    for _, troopInfo in pairs(data["defender"]) do
        troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(troopInfo)
        self:AddTroop(troop)
    end
    if data["defChariot"] then
        troop = BattleCls.CTroop.new()
        troop:InitWithChariotData(data["defChariot"])
        self:AddTroop(troop)
    end
    self.sidesInfo[BattleConstants.Side.DEF].battleBuffs = {}
    for _, data in pairs(data["defTroopBuffList"]) do
        battleBuff = BattleCls.CBattleBuff.new()
        battleBuff:Init(data)
        table.insert(self.sidesInfo[BattleConstants.Side.DEF].battleBuffs, battleBuff)
    end
    self.sidesInfo[BattleConstants.Side.DEF].preAttacker = BattleConstants.TROOP_LOC_NONE

    self.dialogues = data["battleDialogue"]

    if BattleConstants.BattleType.EmperorCity == self.type then
        self.battleName = "battle_name_emperor_city"
    elseif BattleConstants.BattleType.ThreeKindomBattle == self.type then
        self.battleName = "battle_name_three_kindom_battle"
    else
        self.battleName = data["cityName"] or ""
    end
    self.terrain = tonumber(data["terrain"]) or 1

    if nil ~= data["section"] then
        self.section = data["section"]
        self.attScore = data["attWin"]
        self.defScore = data["defWin"]

        self.sectionIdx = 0
    end
end

function Battle:AddTroop(troop)
    troop.battle = self
    table.insert(self.sidesInfo[troop.side].troops, troop)
end

function Battle:RemoveTroop(loc)
    local side = BattleConfig.GetSide(loc)
    for i, troop in pairs(self.sidesInfo[side].troops) do
        if troop.loc == loc then
            table.remove(self.sidesInfo[side].troops, i)
            return
        end
    end
end

-- ???��?????????????????????????PVE
function Battle:IsPvE()
    if  BattleConstants.BattleType.EmperorCity == self.type or
        BattleConstants.BattleType.Fog == self.type or
        BattleConstants.BattleType.PreWarFog == self.type or
        BattleConstants.BattleType.PreWar == self.type or
        BattleConstants.BattleType.PreWarMacro == self.type or
        BattleConstants.BattleType.Replica == self.type or
        BattleConstants.BattleType.BoundlessDungeon == self.type or
        BattleConstants.BattleType.BoundlessDungeonOther == self.type or
        BattleConstants.BattleType.SuitsChapter == self.type or
        BattleConstants.BattleType.EquipmentReplica == self.type or
        BattleConstants.BattleType.ThreeKindomBattle == self.type or
        BattleConstants.BattleType.Story == self.type or
        BattleConstants.BattleType.ColiseumBattle == self.type
    then
        return true
    end

    return false
end

function Battle:IsReplay()
    return  BattleConstants.BattleType.ReplayFile == self.type or
            BattleConstants.BattleType.Replay == self.type or
            BattleConstants.BattleType.ThreeKindomBattle == self.type or
            BattleConstants.BattleType.CrossArenaReplay == self.type
end

function Battle:HasSection()
    return nil ~= self.section and BattleConstants.Sections.NONE ~= self.section
end

function Battle:HasStory()
    return  BattleConstants.BattleType.Fog == self.type or
            BattleConstants.BattleType.PreWarFog == self.type or
            BattleConstants.BattleType.PreWar == self.type or
            BattleConstants.BattleType.PreWarMacro == self.type or
            BattleConstants.BattleType.Story == self.type or
            BattleConstants.BattleType.Replica == self.type
end

function Battle:IsLocalWorld()
    return BattleHelper.IsLocalWorldBattleType(self.type)
end

function Battle:IsCrossWorld()
    return BattleHelper.IsCrossWorldBattleType(self.type)
end

function Battle:IsCrossExpeditionWorld()
    return BattleHelper.IsCrossExpeditionWorldBattleType(self.type)
end

function Battle:IsCrossArena()
    return BattleHelper.IsCrossArenaBattleType(self.type)
end

function Battle:IsCrossColiseum()
    return BattleHelper.IsColiseumBattleType(self.type)
end

function Battle:IsMacro()
    return BattleHelper.IsMacroBattleType(self.type)
end

function Battle:ControlBattleQueue()
    return  BattleConstants.BattleType.ReplayFile ~= self.type and
    
            BattleConstants.BattleType.World ~= self.type and
            BattleConstants.BattleType.WorldDuel ~= self.type and
            BattleConstants.BattleType.WorldMacro ~= self.type and

            BattleConstants.BattleType.PreWar ~= self.type and
            BattleConstants.BattleType.PreWarDuel ~= self.type and
            BattleConstants.BattleType.PreWarMacro ~= self.type and

            BattleConstants.BattleType.CrossWorld ~= self.type and
            BattleConstants.BattleType.CrossWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossWorldMacro ~= self.type and

            BattleConstants.BattleType.CrossExpeditionWorld ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorldMacro ~= self.type and

            BattleConstants.BattleType.CrossConfrontationWorld ~= self.type and
            BattleConstants.BattleType.CrossConfrontationWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossConfrontationWorldMacro ~= self.type and

            BattleConstants.BattleType.AllStarGameWorld ~= self.type and
            BattleConstants.BattleType.AllStarGameWorldMacro ~= self.type and
            BattleConstants.BattleType.AllStarGameWorldDuel ~= self.type
end

function Battle:ControlUltimateSkill()
    if self:IsMacro() then return false end
    
    if (self:IsPvE() and BattleConstants.BattleType.ThreeKindomBattle ~= self.type and BattleConstants.BattleType.Story ~= self.type) or
        BattleConstants.BattleType.Sim == self.type
    then
        return true, BattleConstants.Side.ATT
    end

    if  BattleConstants.BattleType.World == self.type or
        BattleConstants.BattleType.WorldDuel == self.type or
        BattleConstants.BattleType.PreWar == self.type or
        BattleConstants.BattleType.PreWarDuel == self.type or
        BattleConstants.BattleType.CrossWorld == self.type or
        BattleConstants.BattleType.CrossWorldDuel == self.type or
        BattleConstants.BattleType.CrossExpeditionWorld == self.type or
        BattleConstants.BattleType.CrossExpeditionWorldDuel == self.type or
        BattleConstants.BattleType.Arena == self.type or
        BattleConstants.BattleType.CrossArena == self.type
    then
        if self.sidesInfo[BattleConstants.Side.ATT].uniqueId == PlayerData.uniqueId and not self.sidesInfo[BattleConstants.Side.ATT].isDuplicate then
            return true, BattleConstants.Side.ATT
        elseif self.sidesInfo[BattleConstants.Side.DEF].uniqueId == PlayerData.uniqueId and not self.sidesInfo[BattleConstants.Side.DEF].isDuplicate then
            return true, BattleConstants.Side.DEF
        end
    end

    return false
end

function Battle:CanFinishImmediately()
    if  BattleConstants.BattleType.EmperorCity == self.type or
        (BattleConstants.BattleType.EquipmentReplica == self.type and PlayerData.player_lv >= 45) or
        BattleConstants.BattleType.ThreeKindomBattle == self.type
    then
        return true
    end

    return false
end

function Battle:CanQuit()
    if  BattleConstants.BattleType.World == self.type or
        BattleConstants.BattleType.WorldDuel == self.type or
        BattleConstants.BattleType.WorldMacro == self.type or
        BattleConstants.BattleType.PreWar == self.type or
        BattleConstants.BattleType.PreWarDuel == self.type or
        BattleConstants.BattleType.PreWarMacro == self.type or
        BattleConstants.BattleType.CrossWorld == self.type or
        BattleConstants.BattleType.CrossWorldDuel == self.type or
        BattleConstants.BattleType.CrossWorldMacro == self.type or
        BattleConstants.BattleType.CrossExpeditionWorld == self.type or
        BattleConstants.BattleType.CrossExpeditionWorldDuel == self.type or
        BattleConstants.BattleType.CrossExpeditionWorldMacro == self.type or
        BattleConstants.BattleType.Sim == self.type or
        BattleConstants.BattleType.ReplayFile == self.type or
        BattleConstants.BattleType.ThreeKindomBattle == self.type or
        BattleConstants.BattleType.CrossArenaReplay == self.type  or 
        BattleConstants.BattleType.CrossConfrontationWorld == self.type or
        BattleConstants.BattleType.CrossConfrontationWorldMacro == self.type or
        BattleConstants.BattleType.CrossConfrontationWorldDuel == self.type or
        BattleConstants.BattleType.AllStarGameWorld == self.type or
        BattleConstants.BattleType.AllStarGameWorldMacro == self.type or
        BattleConstants.BattleType.AllStarGameWorldDuel == self.type
    then
        return true
    end

    return false
end

function Battle:CanSurrender()
    if GuideMgr.IsGuideInBattle() then return false end

    if  BattleConstants.BattleType.Replica == self.type or 
        BattleConstants.BattleType.EquipmentReplica == self.type or 
        BattleConstants.BattleType.BoundlessDungeon == self.type or
        BattleConstants.BattleType.BoundlessDungeonOther == self.type or 
        BattleConstants.BattleType.SimNew == self.type
    then
        return true, "battle_surrender"
    elseif BattleConstants.BattleType.SuitsChapter == self.type
    then
        return true, "battle_retry"
    end

    return false
end

function Battle:CanSwitchRatioMagnification()
    if BattleConstants.BattleType.ReplayFile == self.type then return true end

    if self:IsReplay() then return false end

    return  BattleConstants.BattleType.World ~= self.type and
            BattleConstants.BattleType.WorldDuel ~= self.type and
            BattleConstants.BattleType.WorldMacro ~= self.type and
            BattleConstants.BattleType.PreWar ~= self.type and
            BattleConstants.BattleType.PreWarDuel ~= self.type and
            BattleConstants.BattleType.PreWarMacro ~= self.type and
            BattleConstants.BattleType.CrossWorld ~= self.type and
            BattleConstants.BattleType.CrossWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossWorldMacro ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorld ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorldMacro ~= self.type and
            BattleConstants.BattleType.Story ~= self.type and
            BattleConstants.BattleType.Arena ~= self.type and
            BattleConstants.BattleType.CrossArena ~= self.type
end

function Battle:ShouldPlaySkill()
    return  BattleConstants.BattleType.World ~= self.type and
            BattleConstants.BattleType.WorldDuel ~= self.type and
            BattleConstants.BattleType.WorldMacro ~= self.type and
            BattleConstants.BattleType.PreWar ~= self.type and
            BattleConstants.BattleType.PreWarDuel ~= self.type and
            BattleConstants.BattleType.PreWarMacro ~= self.type and
            BattleConstants.BattleType.CrossWorld ~= self.type and
            BattleConstants.BattleType.CrossWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossWorldMacro ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorld ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorldMacro ~= self.type and
            BattleConstants.BattleType.CrossExpeditionWorldDuel ~= self.type and
            BattleConstants.BattleType.CrossConfrontationWorldMacro ~= self.type and
            BattleConstants.BattleType.CrossConfrontationWorldDuel ~= self.type and
            BattleConstants.BattleType.AllStarGameWorldMacro ~= self.type and
            BattleConstants.BattleType.AllStarGameWorldDuel ~= self.type
end

function Battle:ShouldShowFightPower()
    return true
    -- return  ConstantConfig.isDebug 
    --         or (BattleConstants.BattleType.Replica ~= self.type and
    --         BattleConstants.BattleType.EquipmentReplica ~= self.type and
    --         BattleConstants.BattleType.BoundlessDungeon ~= self.type and
    --         BattleConstants.BattleType.BoundlessDungeonOther ~= self.type) -- and
    --         -- BattleConstants.BattleType.SuitsChapter ~= self.type
end

function Battle:NeedResumeWhenStart()
    return not BattleScheduler.battle:IsReplay() and
        (   BattleScheduler.battle:IsPvE() or
            BattleConstants.BattleType.Arena == BattleScheduler.battle.type or
            BattleConstants.BattleType.CrossArena == BattleScheduler.battle.type)
end

function Battle:ShouldShowGroundMark()
    return  BattleConstants.BattleType.Arena == BattleScheduler.battle.type or
            BattleConstants.BattleType.CrossArena == BattleScheduler.battle.type
end

function Battle:GetAutoBattleType()
    if  BattleConstants.BattleType.Replica == BattleScheduler.battle.type then return "dungeonsBattleAuto" end
    if  BattleConstants.BattleType.EmperorCity == BattleScheduler.battle.type then return "officialBattleAuto" end
    if  BattleConstants.BattleType.EquipmentReplica == BattleScheduler.battle.type then return "tumulusBattleAuto" end
    if  BattleConstants.BattleType.BoundlessDungeon == BattleScheduler.battle.type or
        BattleConstants.BattleType.BoundlessDungeonOther == BattleScheduler.battle.type then return "endlessBattleAuto" end
    if  BattleConstants.BattleType.SuitsChapter == BattleScheduler.battle.type then return "seriesBattleAuto" end
    if  BattleConstants.BattleType.Arena == BattleScheduler.battle.type then return "localArenaBattleAuto" end
    if  self:IsLocalWorld() then return "worldBattleAuto" end
    if  self:IsCrossWorld() or self:IsCrossExpeditionWorld() or self:IsCrossArena() or self:IsCrossColiseum() then return nil end

    return "otherBattleAuto"
end

return Battle