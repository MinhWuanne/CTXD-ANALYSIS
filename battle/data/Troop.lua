local Troop = class("Troop")

function Troop:InitWithTroopData(data)
    self:SetLoc(BattleConfig.ConverMiniLoc2Loc(data["position"]))

    if nil ~= data["att"] then
        if true == data["att"] then
            self.side = BattleConstants.Side.ATT
        else
            self.side = BattleConstants.Side.DEF
        end
    else
        self.side = BattleConfig.GetSide(self.loc)
    end
    
    self.id = data["id"]
    self.src_id = data["position"]
    self.champId = data["champId"]
    if self.champId >= 1000 and self.champId < 200000 then
        self.champId = math.floor(self.champId / 1000)
    end

    self.uniqueId = data["uniqueId"]
    self.forceId = data["forceId"]
    self.armyId = data["armyId"]

    self.troopName = data["armyName"]

    self.heroName =  data["name"]
    self.heroId = data["heroId"]
    self.heroPic = data["pic"]
    
    self.heroSex = data["sex"]

    self.aptitude = data["aptitude"]
    self.star = data["star"]
    self.quality = data["quality"]

    self.awake = 1 == data["isJuexing"]

    self.soldierName = data["soliderName"]
    self.soldierId = data["soldierId"]
    self.soldierPic = data["actionName"]

    self.type = self.soldierId
    self.isRangeTroop = 
        BattleConstants.TroopType.GONG_JIAN_BING == self.type or
        BattleConstants.TroopType.TOU_SHI_CHE == self.type

    self.isResourceTroop =
        BattleConstants.TroopType.YUN_SHU_DUI == self.type or
        BattleConstants.TroopType.JING_YING_YUN_SHU_DUI == self.type

    self.isChariot = false

    self.lv = data["lv"]

    self.hp = data["hp"]
    self.hpMax = data["maxHp"]

    self.dead = false

    self.casting = false

    self.sp = data["sp"]
    self.spMax = data["maxSp"]

    self.terrainType = data["terrainType"]
    self.terrainValue = data["terrainVal"]

    self.buffs = {}
    self.buffsRemoved = {}
    
    local buff = nil
    for _, buffInfo in pairs(data["buffs"] or {}) do
        buff = BattleCls.CBuff.new()
        buff:Init(buffInfo)
        self:AddBuff(buff)
    end

    self.skillInfo = {}
    if self.isResourceTroop then
        self.skillInfo.type = BattleConstants.SkillType.ORDINARY
        self.skillInfo.id = BattleConstants.SkillId.RES_TROOP_SKILL
    else
        self.skillInfo.type = BattleConstants.SkillType.ULTIMATE
        if data["skillId"] then
            self.skillInfo.id = data["skillId"]
            if self.skillInfo.id >= 1000000 then         -- for npc
                self.skillInfo.id = math.floor(self.skillInfo.id / 1000)
            end
            if BattleMgr.SkillsConfig[tostring(self.skillInfo.id)] then
                self.skillInfo.intro = BattleMgr.SkillsConfig[tostring(self.skillInfo.id)]["first_intro"]
            else
                self.skillInfo.intro = ""
            end
            self.skillInfo.id = BattleHelper.ConvertSkill(self.skillInfo.id);
            self.skillInfo.selectType = data["selectType"]
            self.skillInfo.targetType = data["targetType"]
            self.skillInfo.pic = data["skillPic"]
        end
    end

    self.isSoldierTroop = 0 == data["ifHero"]
    self.isBossTroop = 1 == data["boss"]
    self.isHelperTroop = data["isHelpArmy"]
    self.isNPCHero = self.champId >= 200000

    self.showHero = data["heroShow"]
    self.bubble = data["bubbleLanguageId"]

    self.killNum = data["killNum"] or 0

    self.battle = nil
end

function Troop:InitWithChariotData(data)
    self:SetLoc(BattleConfig.ConverMiniLoc2Loc(data["position"]))
    self.side = BattleConfig.GetSide(self.loc)

    self.id = 0
    self.champId = 0
    self.uniqueId = ""
    self.forceId = 0
    self.armyId = 0

    self.troopName = data["name"]

    self.heroName = data["name"]
    self.heroId = data["id"]
    self.heroPic = data["pic"]
    
    self.heroSex = 1

    self.aptitude = data["quality"]
    self.star = 0
    self.quality = self.aptitude

    self.awake = false

    self.soldierName = ""
    self.soldierId = 0
    self.soldierPic = ""

    self.type = data["id"]

    self.isRangeTroop = not(
        BattleConstants.TroopType.TIE_DUN_DAO_CHE == self.type or
        BattleConstants.TroopType.XIAN_LUO_JU_XIANG == self.type or
        BattleConstants.TroopType.MENG_HUO_SHUAN_NI == self.type or
        BattleConstants.TroopType.ZHAN_ZHENG_JU_SHOU == self.type or
        BattleConstants.TroopType.XUAN_WU_CHONG_CHE == self.type or
        BattleConstants.TroopType.KONG_MING_FEI_TING == self.type or
        BattleConstants.TroopType.NAN_MAN_JU_XIE == self.type)

    self.isChariot = true

    self.lv = 0

    self.hp = 0
    self.hpMax = 0

    self.dead = false

    self.casting = false

    self.sp = data["sp"]
    self.spMax = data["maxSp"]

    self.terrainType = -1
    self.terrainValue = 0

    self.buffs = {}
    self.buffsRemoved = {}

    self.skillInfo = {}
    self.skillInfo.type = BattleConstants.SkillType.CHARIOT
    self.skillInfo.id = data["skillId"]

    self.isSoldierTroop = false
    self.isBossTroop = false
    self.isHelperTroop = false
    self.isNPCHero = false

    self.showHero = false
    self.bubble = nil

    self.killNum = 0

    self.battle = nil
end

function Troop:SetLoc(loc)
    if 0 == loc then
        self.loc = BattleConstants.TROOP_LOC_NONE
    else
        self.loc = loc
    end

    for _, buff in pairs(self.buffs or {}) do
        buff.ownerLoc = self.loc
    end
end

function Troop:AddBuff(buff)
    if false ~= table.indexof(self.buffsRemoved, buff.uId) then
        return false
    end

    self.buffs[buff.uId] = buff
    buff.ownerLoc = self.loc

    return true
end

function Troop:RemoveBuff(uId)
    local buff = self.buffs[uId]
    if nil ~= buff then
        self.buffs[uId] = nil
        buff.ownerLoc = BattleConstants.TROOP_LOC_NONE
    end

    table.insert(self.buffsRemoved, uId)

    return buff
end

function Troop:RemoveAllBuffs()
    for uId, buff in pairs(self.buffs) do
        table.insert(self.buffsRemoved, uId)
    end

    self.buffs = {}
end

function Troop:GetBuff(uId)
    return self.buffs[uId]
end

function Troop:GetBuffStatus()
    local status = {}
    for uId, buff in pairs(self.buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if nil ~= buffCmd.status then
                table.insert(status, buffCmd.status)
            end
        end
    end

    return status
end

function Troop:HasBuffStatus(status)
    for uId, buff in pairs(self.buffs) do
        for _, buffCmd in pairs(buff.buffCmds) do
            if status == buffCmd.status then
                return true, buffCmd
            end
        end
    end

    return false
end

return Troop