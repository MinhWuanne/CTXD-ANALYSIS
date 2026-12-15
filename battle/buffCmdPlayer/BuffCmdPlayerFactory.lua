BuffCmdPlayerFactory = BuffCmdPlayerFactory or {}

function BuffCmdPlayerFactory.CreatePlayer(owner, buffCmd)
    local player = nil

    if BattleConstants.BuffCmdType.STATUS == buffCmd.type then
        if BattleConstants.BuffCmdStatusType.MARK == buffCmd.status then
            if  BattleConstants.BuffId.AO_XIAO_SI_FANG_ENEMY == buffCmd.buff.id or
                BattleConstants.BuffId.AO_XIAO_SI_FANG_ENEMY_AWAKE == buffCmd.buff.id
            then
                player = BattleCls.CBCMarkAoXiaoSiFangPlayer.new()
            elseif  BattleConstants.BuffId.FENG_CHI_DIAN_CHE_ENEMY == buffCmd.buff.id or
                    BattleConstants.BuffId.FENG_CHI_DIAN_CHE_ENEMY_AWAKE == buffCmd.buff.id
            then
                player = BattleCls.CBCStatusPlayer.new()
            else
                player = BattleCls.CBCStatusPlayer.new()
            end
        elseif BattleConstants.BuffCmdStatusType.DISAPPEARED == buffCmd.status then
            player = BattleCls.CBCDisappearedPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == buffCmd.status then
            player = BattleCls.CBCShielderFirePlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_METAL == buffCmd.status then
            player = BattleCls.CBCShielderMetalPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_WHITE_TIGER == buffCmd.status then
            player = BattleCls.CBCShielderWhiteTigerPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC == buffCmd.status then
            player = BattleCls.CBCShielderMagicPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_KAN == buffCmd.status then
            player = BattleCls.CBCShielderKanPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_FALCHION == buffCmd.status then
            player = BattleCls.CBCShielderFalchionPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.SEAL == buffCmd.status then
            player = BattleCls.CBCSealPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.EVOLVATION == buffCmd.status then
            player = BattleCls.CBCEvolvationPlayer.new()
        elseif  BattleConstants.BuffCmdStatusType.SWORD_FEMALE == buffCmd.status or
                BattleConstants.BuffCmdStatusType.SWORD_MALE == buffCmd.status
        then
            player = BattleCls.CBCSwordMaleFamalePlayer.new()
        elseif  BattleConstants.BuffCmdStatusType.SHIELDER_WATER == buffCmd.status or
                BattleConstants.BuffCmdStatusType.SHIELDER_EARTH == buffCmd.status or
                BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE == buffCmd.status
        then
            player = BattleCls.CBCHeroShieldersMaskedPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.TAUNT == buffCmd.status then
            player = BattleCls.CBCTauntPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.BLOODTHIRSTY == buffCmd.status then
            player = BattleCls.CBCBloodthirstyPlayer.new()
        elseif BattleConstants.BuffCmdStatusType.YANXIQIGU == buffCmd.status then
            player = BattleCls.CBLanternBerserkPlayer.new()
        else
            player = BattleCls.CBCStatusPlayer.new()
        end

    elseif BattleConstants.BuffCmdType.ATTR == buffCmd.type then
        player = BattleCls.CBCAttrPlayer.new()
    
    elseif BattleConstants.BuffCmdType.LINKING == buffCmd.type then
        if BattleConstants.BuffId.BAI_ZHAN_XIONG_SHI_ENEMY == buffCmd.buff.id then
            player = BattleCls.CBCLinkingBaiZhanXiongShiPlayer.new()
        elseif  BattleConstants.BuffId.TAI_JI_ZHEN_YAN_ENEMY == buffCmd.buff.id or
                BattleConstants.BuffId.TAI_JI_ZHEN_YAN_ENEMY_AWAKE == buffCmd.buff.id
        then
            player = BattleCls.CBCLinkingTaiJiZhenYanPlayer.new()
        else
            player = BattleCls.CBCLinkingPlayer.new()
        end
    end

    if nil ~= player then
        player:Init(owner, buffCmd)
    end

    return player
end