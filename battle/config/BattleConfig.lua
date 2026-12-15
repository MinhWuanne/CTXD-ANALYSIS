BattleConfig = BattleConfig or { }

BattleConfig.AVATAR_PERSPECTIVE_SCALE = true

BattleConfig.Soldier = { }
BattleConfig.Soldier.SCALE_MULTIPLE = 0.7
BattleConfig.Soldier.SCALE_MULTIPLE_RESOURCE = 1

BattleConfig.Hero = { }
BattleConfig.Hero.SCALE_MULTIPLE = 1

BattleConfig.Boss = { }
BattleConfig.Boss.SCALE_MULTIPLE = 2.4

BattleConfig.Chariot = { }
BattleConfig.Chariot.SCALE_MULTIPLE = 0.8

BattleConfig.Troop = { }
BattleConfig.Troop.TROOP_HEIGHT = 50
BattleConfig.Troop.CHARIOT_HEIGHT = 120

BattleConfig.Camera = { }
BattleConfig.Camera.SKILL_FOCUS_SIDE_POS = cc.p(0, 150)
BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE = 1.1
BattleConfig.Camera.SKILL_FOCUS_CENTER_POS = cc.p(0, 0)
BattleConfig.Camera.SKILL_FOCUS_CENTER_SCALE = 1.15

BattleConfig.Level = { }
BattleConfig.Level.AUTO_BATTLE_SWITCH = 10
BattleConfig.Level.BATTLE_RATIO_MAGNIFICATION_SWITCH = 15

BattleConfig.WAIT_ROUND_TIME = false

BattleConfig.DEFAULT_RATIO = 1.5

BattleConfig.ULTIMATE_SKILL_SELECT_TARGET = false

BattleConfig.ROW_COUNT = 5
BattleConfig.COLUMN_COUNT = 5
BattleConfig.DEF_OFFSET = BattleConfig.ROW_COUNT * BattleConfig.COLUMN_COUNT

BattleConfig.ROW_COUNT_MINI = 3
BattleConfig.COLUMN_COUNT_MINI = 3
BattleConfig.DEF_OFFSET_MINI = BattleConfig.ROW_COUNT_MINI * BattleConfig.COLUMN_COUNT_MINI
BattleConfig.ROW_FIGHTING_MINI = 2

BattleConfig.MACRO_QUEUE_FIRST_ROW = 3
BattleConfig.MACRO_QUEUE_LENGTH = 10

local locsOfAtt = { }
local locsOfDef = { }
for loc = 1, BattleConfig.DEF_OFFSET do
    table.insert(locsOfAtt, loc)
    table.insert(locsOfDef, loc + BattleConfig.DEF_OFFSET)
end

function BattleConfig.ConverMiniLoc2Loc(miniLoc)
    if BattleConstants.TROOP_LOC_NONE == miniLoc then return BattleConstants.TROOP_LOC_NONE end

    local isDef = miniLoc > BattleConfig.DEF_OFFSET_MINI
    if isDef then miniLoc = miniLoc - BattleConfig.DEF_OFFSET_MINI end

    local row = math.ceil(miniLoc / BattleConfig.COLUMN_COUNT_MINI)
    local column = math.mod(miniLoc - 1, BattleConfig.COLUMN_COUNT_MINI) + 1

    local loc = BattleConfig.COLUMN_COUNT *(row - 1) + column + 1
    if isDef then loc = loc + BattleConfig.DEF_OFFSET end

    return loc
end

function BattleConfig.ConverLoc2MiniLoc(loc)
    if BattleConstants.TROOP_LOC_NONE == miniLoc then return BattleConstants.TROOP_LOC_NONE end

    local row = BattleConfig.GetRow(loc)
    local column = BattleConfig.GetColumn(loc) -1

    local miniLoc = BattleConfig.COLUMN_COUNT_MINI *(row - 1) + column

    if BattleConstants.Side.DEF == BattleConfig.GetSide(loc) then miniLoc = miniLoc + BattleConfig.DEF_OFFSET_MINI end

    return miniLoc
end

function BattleConfig.GetLocsOfSide(side)
    if BattleConstants.Side.ATT == side then
        return locsOfAtt
    elseif BattleConstants.Side.DEF == side then
        return locsOfDef
    else
        return { }
    end
end

function BattleConfig.GetSide(loc)
    if loc <= BattleConfig.DEF_OFFSET then
        return BattleConstants.Side.ATT
    elseif loc <= BattleConfig.DEF_OFFSET * 2 then
        return BattleConstants.Side.DEF
    else
        return BattleConstants.Side.NULL
    end
end

function BattleConfig.GetColumn(loc)
    return math.mod(loc - 1, BattleConfig.COLUMN_COUNT) + 1
end

function BattleConfig.GetRow(loc)
    if loc > BattleConfig.DEF_OFFSET then
        loc = loc - BattleConfig.DEF_OFFSET
    end

    return math.ceil(loc / BattleConfig.COLUMN_COUNT)
end

function BattleConfig.GetRowOfMiniLoc(miniLoc)
    if miniLoc > BattleConfig.DEF_OFFSET_MINI then miniLoc = miniLoc - BattleConfig.DEF_OFFSET_MINI end
    return math.ceil(miniLoc / BattleConfig.COLUMN_COUNT_MINI)
end

function BattleConfig.GetColumnOfMiniLoc(miniLoc)
    return math.mod(miniLoc - 1, BattleConfig.COLUMN_COUNT_MINI) + 1
end

function BattleConfig.IsFighting(loc)
    return BattleConfig.GetRow(loc) <= BattleConfig.ROW_FIGHTING_MINI
end

function BattleConfig.GetLocInPrevBattle(loc)
    local mod = math.mod(loc, BattleConfig.COLUMN_COUNT)
    if 0 == mod then mod = BattleConfig.COLUMN_COUNT end

    if loc >= 1 and loc <= BattleConfig.COLUMN_COUNT * 2 then
        return mod + BattleConfig.COLUMN_COUNT * 2
    end

    if loc >= BattleConfig.DEF_OFFSET + 1 and loc <= BattleConfig.DEF_OFFSET + BattleConfig.COLUMN_COUNT * 2 then
        return mod + BattleConfig.DEF_OFFSET + BattleConfig.COLUMN_COUNT * 2
    end

    return BattleConstants.TROOP_LOC_NONE
end

-- 每个位置的坐标
local troopPoses = { }
troopPoses[BattleConstants.Side.ATT] =
{
    cc.p(0,0),cc.p(-200,-275),cc.p(0,-275),cc.p(200,-275),cc.p(0,0),
    cc.p(0,0),cc.p(-200,-500),cc.p(0,-500),cc.p(200,-500),cc.p(0,0),

    cc.p(0,0),cc.p(-200,-750),cc.p(0,-750),cc.p(200,-750),cc.p(0,0),-- not used

    cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0),
    cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0)
}

troopPoses[BattleConstants.Side.DEF] =
{
    cc.p(0,0),cc.p(-200,250),cc.p(0,250),cc.p(200,250),cc.p(0,0),
    cc.p(0,0),cc.p(-200,525),cc.p(0,525),cc.p(200,525),cc.p(0,0),

    cc.p(0,0),cc.p(-200,750),cc.p(0,750),cc.p(200,750),cc.p(0,0),-- not used

    cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0),
    cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0),cc.p(0,0)
}

local troopPosesWorldMacro = { }
troopPosesWorldMacro[BattleConstants.Side.ATT] =
{
    cc.p(-800,-250),cc.p(-300,-250),cc.p(0,-250),cc.p(300,-250),cc.p(800,-250),
    cc.p(-800,-550),cc.p(-300,-550),cc.p(0,-550),cc.p(300,-550),cc.p(800,-550),

    cc.p(-800,-750),cc.p(-300,-750),cc.p(0,-750),cc.p(300,-750),cc.p(800,-750),-- not using

    cc.p(-800,-850),cc.p(-400,-850),cc.p(0,-850),cc.p(400,-850),cc.p(800,-850),
    cc.p(-800,-1150),cc.p(-400,-1150),cc.p(0,-1150),cc.p(400,-1150),cc.p(800,-1150)
}

troopPosesWorldMacro[BattleConstants.Side.DEF] =
{
    cc.p(-800,250),cc.p(-300,250),cc.p(0,250),cc.p(300,250),cc.p(800,250),
    cc.p(-800,550),cc.p(-300,550),cc.p(0,550),cc.p(300,550),cc.p(800,550),

    cc.p(-800,750),cc.p(-300,750),cc.p(0,750),cc.p(300,750),cc.p(600,750),-- not using

    cc.p(-800,1800),cc.p(-400,1800),cc.p(0,1800),cc.p(400,1800),cc.p(800,1800),
    cc.p(-800,2200),cc.p(-400,2200),cc.p(0,2200),cc.p(400,2200),cc.p(800,2200)
}

BattleConfig.usingTroopPosesWorldMacro = false

function BattleConfig.GetTroopPos(loc)
    if loc < 1 or loc > BattleConfig.DEF_OFFSET * 2 then return cc.p(0, 0) end

    local side = BattleConfig.GetSide(loc)
    if BattleConstants.Side.DEF == side then
        loc = loc - BattleConfig.DEF_OFFSET
    end

    if BattleConfig.usingTroopPosesWorldMacro then
        return cc.p(troopPosesWorldMacro[side][loc])
    else
        return cc.p(troopPoses[side][loc])
    end
end

function BattleConfig.GetHeroSoloPos(side)
    local pos = cc.p(0,-900)
    if BattleConstants.Side.DEF == side then
        pos.y = - pos.y
    end

    return pos
end

function BattleConfig.GetHeroSoloedPos(side)
    local pos = cc.p(0,-50)
    if BattleConstants.Side.DEF == side then
        pos.y = - pos.y
    end

    return pos
end

function BattleConfig.GetTroopSoloPos(idx)
    local poses = {
        cc.p(-300,-180),cc.p(300,-180),
        cc.p(-300,-340),cc.p(300,-340),
        cc.p(-300,-500),cc.p(300,-500)
    }
    if idx <= BattleConfig.DEF_OFFSET then
        return poses[idx]
    else
        return cc.p(poses[idx - BattleConfig.DEF_OFFSET].x,- poses[idx - BattleConfig.DEF_OFFSET].y)
    end
end

-- 每个英雄的小兵位置
local troopFormations = { }
local troopFormationsOrdered = { }
-----
troopFormations[BattleConstants.TroopType.TOU_SHI_CHE] = { }
troopFormations[BattleConstants.TroopType.TOU_SHI_CHE][BattleConstants.FormationType.NORMAL] = {
    cc.p(0,90),
    cc.p(-35,-20),cc.p(35,-20),
}
-----
troopFormations[BattleConstants.TroopType.QING_QI_BING] = { }
troopFormations[BattleConstants.TroopType.QING_QI_BING][BattleConstants.FormationType.NORMAL] = {
    cc.p(0,90),

    cc.p(-50,-10),cc.p(0,-10),cc.p(50,-10),
    cc.p(-50,-65),cc.p(0,-65),cc.p(50,-65),
}
troopFormations[BattleConstants.TroopType.QING_QI_BING][BattleConstants.FormationType.ATTACK] = {
    cc.p(0,90),
    cc.p(0,45),
    cc.p(-25,-10),cc.p(25,-10),
    cc.p(-50,-65),cc.p(0,-65),cc.p(50,-65),
}
-----
troopFormations[BattleConstants.TroopType.GONG_JIAN_BING] = { }
troopFormations[BattleConstants.TroopType.GONG_JIAN_BING][BattleConstants.FormationType.NORMAL] = {
    cc.p(0,90),

    cc.p(-60,20),cc.p(-30,20),cc.p(0,20),cc.p(30,20),cc.p(60,20),
    cc.p(-60,-30),cc.p(-30,-30),cc.p(0,-30),cc.p(30,-30),cc.p(60,-30),
    cc.p(-60,-80),cc.p(-30,-80),cc.p(0,-80),cc.p(30,-80),cc.p(60,-80)
}
troopFormations[BattleConstants.TroopType.GONG_JIAN_BING][BattleConstants.FormationType.ATTACK] = {
    cc.p(0,90),

    cc.p(-90,20),cc.p(-60,20),cc.p(-30,20),cc.p(0,20),cc.p(30,20),cc.p(60,20),cc.p(90,20),
    cc.p(-105,-30),cc.p(-75,-30),cc.p(-45,-30),cc.p(-15,-30),cc.p(15,-30),cc.p(45,-30),cc.p(75,-30),cc.p(105,-30)
}
-----
troopFormations[BattleConstants.TroopType.DAO_DUN_BING] = { }
troopFormations[BattleConstants.TroopType.DAO_DUN_BING][BattleConstants.FormationType.NORMAL] = {
    cc.p(0,90),

    cc.p(-60,20),cc.p(-30,20),cc.p(0,20),cc.p(30,20),cc.p(60,20),
    cc.p(-60,-30),cc.p(-30,-30),cc.p(0,-30),cc.p(30,-30),cc.p(60,-30),
    cc.p(-60,-80),cc.p(-30,-80),cc.p(0,-80),cc.p(30,-80),cc.p(60,-80)
}
troopFormations[BattleConstants.TroopType.DAO_DUN_BING][BattleConstants.FormationType.ATTACK] = {
    cc.p(0,90),

    cc.p(0,0),cc.p(-25,25),cc.p(25,25),cc.p(-50,50),cc.p(50,50),cc.p(-75,75),cc.p(75,75),
    cc.p(-15,-60),cc.p(15,-60),cc.p(-40,-35),cc.p(40,-35),cc.p(-65,-10),cc.p(65,-10),cc.p(-90,15),cc.p(90,15)

}
-----
troopFormations[BattleConstants.TroopType.WU_NV] = { }
troopFormations[BattleConstants.TroopType.WU_NV][BattleConstants.FormationType.NORMAL] = 
    table.deepCopy(troopFormations[BattleConstants.TroopType.DAO_DUN_BING][BattleConstants.FormationType.NORMAL])
troopFormations[BattleConstants.TroopType.WU_NV][BattleConstants.FormationType.ATTACK] = {
    cc.p(0,90),

    cc.p(15,50),cc.p(-15,50),cc.p(40,40),cc.p(-40,40),cc.p(60,20),cc.p(-60,20),cc.p(70,0),cc.p(-70,0),
    cc.p(0,20),cc.p(25,10),cc.p(-25,10),cc.p(50,-10),cc.p(-50,-10),cc.p(60,-30),cc.p(-60,-30)
}
-----
troopFormations[BattleConstants.TroopType.TIE_TI_CHAO_CHE] = { }
troopFormations[BattleConstants.TroopType.TIE_TI_CHAO_CHE][BattleConstants.FormationType.NORMAL] = {
    cc.p(0,0)
}
-----
troopFormations[BattleConstants.TroopType.YUN_SHU_DUI] = { }
troopFormations[BattleConstants.TroopType.YUN_SHU_DUI][BattleConstants.FormationType.NORMAL] = {
    cc.p(0,90),
    cc.p(-35,-20),cc.p(35,-20),
}
-----
troopFormations[BattleConstants.TroopType.JING_YING_YUN_SHU_DUI] = { }
troopFormations[BattleConstants.TroopType.JING_YING_YUN_SHU_DUI][BattleConstants.FormationType.NORMAL] = 
    table.deepCopy(troopFormations[BattleConstants.TroopType.YUN_SHU_DUI][BattleConstants.FormationType.NORMAL])

local troopFormationScale = 1
function BattleConfig.InitTroopFormationScale(scale)
    troopFormationScale = scale
    troopFormationsOrdered = {}
end

function BattleConfig.IsTroopChariot(troopType)
    return BattleConstants.TroopType.TIE_TI_CHAO_CHE == troopType or
    BattleConstants.TroopType.SHUI_LU_ZOU_GE == troopType or
    BattleConstants.TroopType.BI_LEI_FEI_TI == troopType or
    BattleConstants.TroopType.MU_NUI_LIU_MA == troopType or
    BattleConstants.TroopType.XUAN_WU_CHONG_CHE == troopType or
    BattleConstants.TroopType.MENG_HUO_SHUAN_NI == troopType or
    BattleConstants.TroopType.ZHAN_ZHENG_JU_SHOU == troopType or
    BattleConstants.TroopType.JI_TIE_LIAN_NU == troopType or
    BattleConstants.TroopType.MIE_JUE_LONG_PAO == troopType or
    BattleConstants.TroopType.PI_LI_FEI_SHI == troopType or
    BattleConstants.TroopType.NAN_MAN_JU_XIE == troopType or
    BattleConstants.TroopType.XUAN_JIA_ZHAN_LANG == troopType or
    BattleConstants.TroopType.TIE_DUN_DAO_CHE == troopType or
    BattleConstants.TroopType.XIAN_LUO_JU_XIANG == troopType or
    BattleConstants.TroopType.KONG_MING_FEI_TING == troopType
end

function BattleConfig.GetShootType(heroName)
    if  "pangtong" == heroName or
        "luxun" == heroName or
        "luzhi" == heroName or
        "mayunlu" == heroName or
        "huanggai" == heroName or
        "zhouyu" == heroName or
        "lvlingqi" == heroName
    then
        return BattleConstants.ShotType.FIREBALL
    elseif "huangzhong" == heroName or
        "taishici" == heroName
    then
        return BattleConstants.ShotType.HUGE_ARROW
    elseif "sunshangxiang" == heroName then
        return BattleConstants.ShotType.FLY_WHEEL
    elseif "xiahouyuan" == heroName then
        return BattleConstants.ShotType.BLUE_ARROW 
    else
        return BattleConstants.ShotType.ARROW
    end
end

function BattleConfig.GetAvatarMoveSpeed(avatarType, soldierType)
    if BattleConstants.AvatarType.HERO == avatarType then
        return 300
    elseif BattleConstants.AvatarType.SOLDIER == avatarType then
        return 300
    end
end

function BattleConfig.CanStatusBuffCmdBeStacked(buffCmd)
    return  BattleConstants.BuffCmdStatusType.STUN == buffCmd or
            BattleConstants.BuffCmdStatusType.SILENT == buffCmd or
            BattleConstants.BuffCmdStatusType.CHAOS == buffCmd or
            BattleConstants.BuffCmdStatusType.BURNING == buffCmd or
            BattleConstants.BuffCmdStatusType.BLEEDING == buffCmd or
            BattleConstants.BuffCmdStatusType.POISONED == buffCmd or
            BattleConstants.BuffCmdStatusType.ACCUMULATE == buffCmd or
            BattleConstants.BuffCmdStatusType.FROZEN == buffCmd or
            BattleConstants.BuffCmdStatusType.MARK == buffCmd or
            BattleConstants.BuffCmdStatusType.SHOCKED == buffCmd or
            BattleConstants.BuffCmdStatusType.ROARED == buffCmd or
            BattleConstants.BuffCmdStatusType.BLAZING_OIL == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER_WATER == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER_EARTH == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER_KAN == buffCmd or
            BattleConstants.BuffCmdStatusType.STRENGTHEN_BUFF == buffCmd or
            BattleConstants.BuffCmdStatusType.BLOODTHIRSTY == buffCmd or
            BattleConstants.BuffCmdStatusType.TAUNT == buffCmd or
            BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == buffCmd or
            BattleConstants.BuffCmdStatusType.FIREMETEORS == buffCmd
end

function BattleConfig.GetChariotHeight(chariotType)
    if BattleConstants.TroopType.KONG_MING_FEI_TING == chariotType then
        return 100
    end
    
    return 0
end

function BattleConfig.GetTroopFormation(troopType, formationType, side)
    if nil == troopFormations[troopType] then
        if BattleConfig.IsTroopChariot(troopType) then
            troopType = BattleConstants.TroopType.TIE_TI_CHAO_CHE
        else
            troopType = BattleConstants.TroopType.DAO_DUN_BING
        end
    end
    if nil == troopFormations[troopType][formationType] then
        formationType = BattleConstants.FormationType.NORMAL
    end

    local formation = troopFormations[troopType][formationType]

    if nil == troopFormationsOrdered[formation] then
        troopFormationsOrdered[formation] = { }
    end

    local formationOrdered
    if nil == troopFormationsOrdered[formation][formationType] then
        troopFormationsOrdered[formation][formationType] = { }
        troopFormationsOrdered[formation][formationType][BattleConstants.Side.ATT] = table.deepCopy(formation)
        formationOrdered = troopFormationsOrdered[formation][formationType][BattleConstants.Side.ATT]

        for _, pos in pairs(formationOrdered) do
            pos.x = pos.x * troopFormationScale
            pos.y = pos.y * troopFormationScale
        end

        local heroPos = table.remove(formationOrdered, 1)
        if nil ~= next(formationOrdered) then
            local centerPos = cc.p(0, formationOrdered[1].y)
            for _, pos in pairs(formationOrdered) do
                pos.dist = (pos.x - centerPos.x) ^ 2 + (pos.y - centerPos.y) ^ 2
            end
            table.sort(formationOrdered, function(pos1, pos2)
                if pos1.dist < pos2.dist then
                    return true
                elseif pos1.dist > pos2.dist then
                    return false
                else
                    if math.abs(pos1.y) < math.abs(pos2.y) then
                        return true
                    elseif math.abs(pos1.y) > math.abs(pos2.y) then
                        return false
                    else
                        return pos1.x < pos2.x
                    end
                end
            end)
        end
        table.insert(formationOrdered, 1, heroPos)
    
    else
        formationOrdered = troopFormationsOrdered[formation][formationType][BattleConstants.Side.ATT]
    end

    if BattleConstants.Side.DEF == side then
        if nil == troopFormationsOrdered[formation][formationType][BattleConstants.Side.DEF] then
            formationOrdered = table.deepCopy(formationOrdered)
            for _, p in pairs(formationOrdered) do
                p.y = - p.y
            end
            troopFormationsOrdered[formation][formationType][BattleConstants.Side.DEF] = formationOrdered
        else
            formationOrdered = troopFormationsOrdered[formation][formationType][BattleConstants.Side.DEF]
        end
    end

    return formationOrdered
end

function BattleConfig.GetRangeAttackFormation(troopType, side)
    local formation = rangeAttackFormations[troopType]

    if nil ~= formation and BattleConstants.Side.DEF == side then
        formation = table.deepCopy(formation)
        for _, p in pairs(formation) do
            p.y = - p.y
        end
    end

    return formation
end

function BattleConfig.GetCloseAttackPos(attacker, target)
    local targetPos = target:GetPosSandbox()

    if attacker:GetData().side ~= target:GetData().side then
        if BattleConstants.Side.DEF == target:GetData().side then
            targetPos.y = targetPos.y - 130
        else
            targetPos.y = targetPos.y + 130
        end

    elseif BattleConstants.Side.ATT == attacker:GetData().side then
        targetPos.y = targetPos.y - 130
    else
        targetPos.y = targetPos.y + 130
    end

    return targetPos
end

function BattleConfig.GetTroopEnterFromPos(loc)
    if loc < 1 or loc > BattleConfig.DEF_OFFSET * 2 then return cc.p(0, 0) end

    local pos = BattleConfig.GetTroopPos(loc)

    if loc <= BattleConfig.DEF_OFFSET then
        return cc.p(pos.x,-700)
    else
        return cc.p(pos.x, 700)
    end
end

function BattleConfig.GetTroopEnterDelay(loc)
    if 1 == BattleConfig.GetRow(loc) then
        return 0
    elseif 2 == BattleConfig.GetRow(loc) then
        return 1
    else
        return 2
    end
end

--------------------------------------------------------------------

function BattleConfig.GetQueueLoc(posInQueue, side)
    local row = math.ceil(posInQueue / BattleConfig.COLUMN_COUNT) + BattleConfig.MACRO_QUEUE_FIRST_ROW
    local center = math.ceil(BattleConfig.COLUMN_COUNT / 2) +(row - 1) * BattleConfig.COLUMN_COUNT
    local mod =(posInQueue - 1) % BattleConfig.COLUMN_COUNT + 1
    local loc
    if 0 == mod % 2 then
        loc = center + mod / 2
    else
        loc = center - math.floor(mod / 2)
    end

    if BattleConstants.Side.DEF == side then
        loc = loc + BattleConfig.DEF_OFFSET
    end

    return loc
end

function BattleConfig.GetFightDuelLoc(idx, side)
    assert(1 == idx or 2 == idx)

    local loc
    if 1 == idx then
        loc = 1
    elseif 2 == idx then
        loc = BattleConfig.COLUMN_COUNT
    else
        error("duel index orror")
    end

    if BattleConstants.Side.DEF == side then
        loc = loc + BattleConfig.DEF_OFFSET
    end

    return loc
end