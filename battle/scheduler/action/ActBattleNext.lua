local ActBattleNext = class("ActBattleNext", BattleCls.CActBase)

function ActBattleNext:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)
    
    self.type = BattleConstants.ActType.BATTLE_NEXT

    local data = data["battleInfo"]

    self.side = data["side"]

    local troop = nil
    self.troops = {}

    if BattleConstants.Side.ATT == self.side then
        self.name = data["attName"]
        self.hpMax = data["attMaxHp"]
        self.forceId = data["attForceId"]
        self.uniqueId = data["attId"] or ""
        self.playerLv = data["attLevel"] or 1
        self.armyId = data["attArmyId"]
        self.fightPower = data["attFightPower"] or 0
        self.playerPic = data["attPic"] or ""
        self.chiefHeroName = data["attCaptainName"] or ""
        self.isDuplicate = data["attDuplicateArmy"] or false
        for _, troopInfo in pairs(data["attacker"]) do
            troop = BattleCls.CTroop.new()
            troop:InitWithTroopData(troopInfo)
            table.insert(self.troops, troop)
        end
        if data["attChariot"] then
            troop = BattleCls.CTroop.new()
            troop:InitWithChariotData(data["attChariot"])
            table.insert(self.troops, troop)
        end
    
    elseif BattleConstants.Side.DEF == self.side then
        self.name = data["defName"]
        self.hpMax = data["defMaxHp"]
        self.forceId = data["defForceId"]
        self.uniqueId = data["defId"] or ""
        self.armyId = data["defArmyId"]
        self.playerLv = data["defLevel"] or 1
        self.fightPower = data["defFightPower"] or 0
        self.playerPic = data["defPic"] or ""
        self.chiefHeroName = data["defCaptainName"] or ""
        self.isDuplicate = data["defDuplicateArmy"] or false
        for _, troopInfo in pairs(data["defender"]) do
            troop = BattleCls.CTroop.new()
            troop:InitWithTroopData(troopInfo)
            table.insert(self.troops, troop)
        end
        if data["defChariot"] then
            troop = BattleCls.CTroop.new()
            troop:InitWithChariotData(data["defChariot"])
            table.insert(self.troops, troop)
        end

        self.killNum = data["attKillNum"] or 0
    end

    self.killNum = {}
    self.killNum[BattleConstants.Side.ATT] = data["attKillNum"] or 0
    self.killNum[BattleConstants.Side.DEF] = data["defKillNum"] or 0

    self.battleBuffs = {}
    local battleBuff = nil
    self.battleBuffs[BattleConstants.Side.ATT] = {}
    for _, data in pairs(data["attTroopBuffList"]) do
        battleBuff = BattleCls.CBattleBuff.new()
        battleBuff:Init(data)
        table.insert(self.battleBuffs[BattleConstants.Side.ATT], battleBuff)
    end
    self.battleBuffs[BattleConstants.Side.DEF] = {}
    for _, data in pairs(data["defTroopBuffList"]) do
        battleBuff = BattleCls.CBattleBuff.new()
        battleBuff:Init(data)
        table.insert(self.battleBuffs[BattleConstants.Side.DEF], battleBuff)
    end

    self.dialogues = data["battleDialogue"]
end

return ActBattleNext